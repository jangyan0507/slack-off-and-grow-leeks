import { common } from '@kit.AbilityKit'
import {
  AchievementProgress,
  ChartPoint,
  DecorationCatalog,
  DecorationInfo,
  DecorationItem,
  Land,
  LandItem,
  LeekStage,
  SignInResult,
  StageInfo,
  UserData
} from './UserData'
import { StorageService } from '../storage/StorageService'
import { TimerService } from '../service/TimerService'
import { AchievementService } from '../service/AchievementService'
import { SignInService } from '../service/SignInService'
import { FormService } from '../service/FormService'
import { NotificationService } from '../service/NotificationService'
import { ReminderService } from '../service/ReminderService'
import { StatsService } from '../service/StatsService'
import { DateUtil } from '../utils/DateUtil'
import { RankingTracker } from './RankingTracker'

const CONTEXT_KEY: string = 'abilityContext'
/** 周末点到第几次才放行 */
const WEEKEND_ALLOW_TRY: number = 3
const WEEKEND_TRIES_KEY: string = 'weekend_tries'
const CELEBRATED_DAY_KEY: string = 'celebrated_day'
const WEEKEND_REFUSE_TEXTS: string[] = [
  '今天周末，牛马也该休息一下啦 🐴 去睡个懒觉吧',
  '周末还想摸鱼？老板都在家躺平了，你摸给谁看 😂'
]
/** 单日摸鱼达到这个分钟数，触发爆炸庆祝 */
const MODEL_FISH_MINUTES: number = 240
/** 摸鱼时随机触发“老板靠近”提示，间隔在这个区间内随机（分钟） */
const BOSS_ALERT_MIN_DELAY: number = 4
const BOSS_ALERT_MAX_DELAY: number = 12

@ObservedV2
export class UserViewModel {
  @Trace coins: number = 0
  @Trace exp: number = 0
  @Trace totalMinutes: number = 0
  @Trace todayMinutes: number = 0
  @Trace lands: number = 1

  @Trace stage: number = 0
  @Trace stageName: string = '种子'
  @Trace stageIcon: string = '🌱'
  @Trace nextLevelExp: number = 100
  @Trace progressPercentage: number = 0

  @Trace isTimerRunning: boolean = false
  @Trace sessionActive: boolean = false
  @Trace timerMinutes: number = 0
  @Trace timerSeconds: number = 0

  @Trace achievements: string[] = []
  @Trace decorations: string[] = []
  @Trace signInDays: number = 0
  @Trace signedToday: boolean = false

  @Trace isReady: boolean = false
  @Trace funText: string = '老板开会中…安全摸鱼指数 95%'

  private data: UserData = StorageService.createDefaultUserData()
  private storage: StorageService = StorageService.getInstance()
  private timer: TimerService = new TimerService()
  private noticeHandler: (message: string) => void = () => {
  }
  private celebrateHandler: () => void = () => {
  }
  private sessionCommittedMinutes: number = 0
  private celebratedDay: string = ''
  private weekendTries: number = 0
  private weekendTryDay: string = ''
  private lastCardRefreshMinute: number = -1
  /** 下一次随机触发“老板靠近”提醒的分钟数 */
  private nextBossAlertMinute: number = BOSS_ALERT_MAX_DELAY

  constructor() {
  }

  setCelebrateHandler(handler: () => void): void {
    this.celebrateHandler = handler
  }

  setNoticeHandler(handler: (message: string) => void): void {
    this.noticeHandler = handler
  }

  async initializeData(): Promise<void> {
    try {
      const context: common.UIAbilityContext | undefined = AppStorage.get<common.UIAbilityContext>(CONTEXT_KEY)
      if (context !== undefined) {
        await this.storage.init(context)
      }
      const loaded: UserData = await this.storage.getUserData()
      this.data = loaded
      this.resetTodayIfNeeded()
      this.applyDataToView()
      this.isReady = true
      this.sessionCommittedMinutes = loaded.sessionCommittedMinutes
      await RankingTracker.init(loaded.timerRunning)
      await this.loadWeekendTries()
      this.celebratedDay = await this.storage.getText(CELEBRATED_DAY_KEY)

      if (loaded.timerRunning) {
        if (loaded.sessionStartAt <= 0) {
          loaded.sessionStartAt = Date.now()
        }
        this.sessionActive = true
        this.isTimerRunning = true
        this.refreshTimerDisplay()
        this.scheduleNextBossAlert()
        this.timer.start(() => this.onTick())
        this.onTick()
        NotificationService.publishTimer(this.timerMinutes, this.stageName, false)
      } else if (loaded.sessionElapsedMs > 0) {
        this.sessionActive = true
        this.isTimerRunning = false
        this.refreshTimerDisplay()
        NotificationService.publishTimer(this.timerMinutes, this.stageName, true)
      }

      this.updateFunText()
      this.refreshForm()
      ReminderService.scheduleIfNeeded()
    } catch (err) {
      console.error(`Failed to initialize view model: ${JSON.stringify(err)}`)
    }
  }

  private async loadWeekendTries(): Promise<void> {
    const saved: string = await this.storage.getText(WEEKEND_TRIES_KEY)
    const parts: string[] = saved.split('|')
    if (parts.length === 2 && parts[0] === DateUtil.todayString()) {
      const count: number = Number(parts[1])
      if (Number.isFinite(count) && count >= 0) {
        this.weekendTryDay = parts[0]
        this.weekendTries = count
      }
    }
  }

  private saveWeekendTries(): void {
    this.storage.putText(WEEKEND_TRIES_KEY, `${this.weekendTryDay}|${this.weekendTries}`)
  }

  startTimer(): void {
    if (this.sessionActive) {
      if (!this.isTimerRunning) {
        this.resumeTimer()
      }
      return
    }

    let startNotice: string = '开始摸鱼，韭菜开始生长啦 🌱'
    const weekday: number = new Date().getDay()
    if (weekday === 0 || weekday === 6) {
      const todayKey: string = DateUtil.todayString()
      if (this.weekendTryDay !== todayKey) {
        this.weekendTryDay = todayKey
        this.weekendTries = 0
      }
      this.weekendTries++
      this.saveWeekendTries()
      if (this.weekendTries < WEEKEND_ALLOW_TRY) {
        this.noticeHandler(WEEKEND_REFUSE_TEXTS[this.weekendTries - 1])
        return
      }
      if (this.weekendTries === WEEKEND_ALLOW_TRY) {
        startNotice = '好吧，牛马上班的心果然坚定 🐂 周末加班摸鱼，开始！'
      }
    }

    this.data.sessionStartAt = Date.now()
    this.data.sessionElapsedMs = 0
    this.data.sessionCommittedMinutes = 0
    this.data.timerRunning = true
    this.sessionCommittedMinutes = 0
    this.scheduleNextBossAlert()
    this.sessionActive = true
    this.isTimerRunning = true
    this.timerMinutes = 0
    this.timerSeconds = 0

    this.timer.start(() => this.onTick())
    RankingTracker.setRunning(true)
    this.updateFunText()
    this.noticeHandler(startNotice)
    this.save()
    this.refreshForm()
    NotificationService.ensureEnabled().then(() => {
      NotificationService.publishTimer(0, this.stageName, false)
    })
  }

  pauseTimer(): void {
    if (!this.isTimerRunning) {
      return
    }
    this.onTick()
    if (this.data.sessionStartAt > 0) {
      this.data.sessionElapsedMs += Date.now() - this.data.sessionStartAt
      this.data.sessionStartAt = 0
    }
    this.timer.stop()
    this.isTimerRunning = false
    RankingTracker.setRunning(false)
    this.data.timerRunning = false
    this.data.sessionElapsedMs = this.currentSessionMs()
    this.save()
    this.noticeHandler('已暂停，记得回来继续摸鱼')
    this.refreshForm()
    NotificationService.publishTimer(this.timerMinutes, this.stageName, true)
  }

  resumeTimer(): void {
    if (!this.sessionActive) {
      this.startTimer()
      return
    }
    if (this.isTimerRunning) {
      return
    }
    this.data.sessionStartAt = Date.now()
    this.data.timerRunning = true
    this.isTimerRunning = true
    this.timer.start(() => this.onTick())
    RankingTracker.setRunning(true)
    this.onTick()
    this.noticeHandler('继续摸鱼，韭菜偷偷长高了')
    this.save()
    this.refreshForm()
    NotificationService.publishTimer(this.timerMinutes, this.stageName, false)
  }

  stopTimer(): void {
    if (!this.sessionActive) {
      return
    }
    this.onTick()
    this.timer.stop()
    this.isTimerRunning = false
    this.sessionActive = false
    RankingTracker.setRunning(false)

    this.data.timerRunning = false
    this.data.sessionStartAt = 0
    this.data.sessionElapsedMs = 0
    this.data.sessionCommittedMinutes = 0
    this.sessionCommittedMinutes = 0
    this.nextBossAlertMinute = BOSS_ALERT_MAX_DELAY
    this.timerMinutes = 0
    this.timerSeconds = 0

    this.recalcStage()
    this.checkAchievements()
    this.applyDataToView()
    this.save()
    this.noticeHandler(`本次摸鱼结束，今天累计摸鱼${this.todayMinutes}分钟`)
    this.refreshForm()
    NotificationService.cancelTimer()
  }

  dailySignIn(): SignInResult {
    const result: SignInResult = SignInService.checkDailySignIn(this.data)
    this.signedToday = SignInService.isSignedToday(this.data)
    if (result.success) {
      this.applyDataToView()
      this.save()
      this.refreshForm()
    }
    return result
  }

  purchaseNextLand(): boolean {
    if (this.data.lands >= Land.getMaxLands()) {
      this.noticeHandler('土地已经全部解锁啦')
      return false
    }
    const price: number = Land.getNextLandPrice(this.data.lands)
    if (this.data.coins < price) {
      this.noticeHandler('金币不够，再去摸会儿鱼吧')
      return false
    }
    this.data.coins -= price
    this.data.lands += 1
    this.applyDataToView()
    this.save()
    this.noticeHandler(`成功解锁第 ${this.data.lands} 块土地`)
    this.refreshForm()
    return true
  }

  purchaseDecoration(id: string): boolean {
    const info: DecorationInfo | undefined = DecorationCatalog.getById(id)
    if (info === undefined) {
      return false
    }
    if (this.data.decorations.indexOf(id) >= 0) {
      this.noticeHandler('这个装饰已经拥有啦')
      return false
    }
    if (this.data.coins < info.price) {
      this.noticeHandler('金币不够，再去摸会儿鱼吧')
      return false
    }
    this.data.coins -= info.price
    this.data.decorations.push(id)
    this.applyDataToView()
    this.save()
    this.noticeHandler(`成功购买「${info.name}」`)
    this.refreshForm()
    return true
  }

  getLandItems(): LandItem[] {
    const items: LandItem[] = []
    for (let i = 0; i < Land.getMaxLands(); i++) {
      items.push({
        index: i,
        price: Land.getLandPrice(i),
        owned: i < this.lands
      })
    }
    return items
  }

  getDecorationItems(): DecorationItem[] {
    const items: DecorationItem[] = []
    const all: DecorationInfo[] = DecorationCatalog.getAll()
    for (let i = 0; i < all.length; i++) {
      const info: DecorationInfo = all[i]
      items.push({
        id: info.id,
        name: info.name,
        icon: info.icon,
        speedBoost: info.speedBoost,
        price: info.price,
        owned: this.decorations.indexOf(info.id) >= 0
      })
    }
    return items
  }

  getAchievementProgress(): AchievementProgress[] {
    return AchievementService.getProgress(this.exp, this.totalMinutes, this.achievements)
  }

  getTotalHoursText(): string {
    if (this.totalMinutes < 60) {
      return `${this.totalMinutes}分钟`
    }
    const hours: number = Math.floor(this.totalMinutes / 60)
    const minutes: number = this.totalMinutes % 60
    return `${hours}小时${minutes}分钟`
  }

  /** 最近 7 天每日摸鱼折线数据 */
  getDailyChart(): ChartPoint[] {
    return StatsService.buildDaily(this.data, 7)
  }

  /** 最近 6 周每周摸鱼折线数据 */
  getWeeklyChart(): ChartPoint[] {
    return StatsService.buildWeekly(this.data, 6)
  }

  /** 最近 6 个月每月摸鱼折线数据 */
  getMonthlyChart(): ChartPoint[] {
    return StatsService.buildMonthly(this.data, 6)
  }

  destroy(): void {
    this.timer.stop()
    this.save()
  }

  private onTick(): void {
    const elapsedMs: number = this.currentSessionMs()
    this.timerMinutes = Math.floor(elapsedMs / 60000)
    this.timerSeconds = Math.floor(elapsedMs / 1000) % 60

    const totalSessionMinutes: number = Math.floor(elapsedMs / 60000)
    if (totalSessionMinutes > this.sessionCommittedMinutes) {
      const delta: number = totalSessionMinutes - this.sessionCommittedMinutes
      this.sessionCommittedMinutes = totalSessionMinutes
      this.commitMinutes(delta)
    }

    // 随机触发“老板靠近”提示，不再固定 15 分钟
    if (this.isTimerRunning && this.timerMinutes >= this.nextBossAlertMinute) {
      this.triggerBossAlert()
      this.scheduleNextBossAlert()
    }
  }

  /** 在 [MIN, MAX] 分钟内随机安排下一次“老板靠近”提示 */
  private scheduleNextBossAlert(): void {
    const span: number = BOSS_ALERT_MAX_DELAY - BOSS_ALERT_MIN_DELAY + 1
    const delay: number = BOSS_ALERT_MIN_DELAY + Math.floor(Math.random() * span)
    this.nextBossAlertMinute = this.timerMinutes + delay
  }

  private triggerBossAlert(): void {
    const danger: number = 80 + Math.floor(Math.random() * 20)
    this.funText = `⚠️ 检测到老板靠近，危险指数 ${danger}%`
    this.noticeHandler(`⚠️ 检测到老板靠近！已摸鱼 ${this.timerMinutes} 分钟，快切屏！`)
    NotificationService.publishBossAlert(this.timerMinutes)
  }

  private currentSessionMs(): number {
    let elapsed: number = this.data.sessionElapsedMs
    if (this.data.sessionStartAt > 0) {
      elapsed += Date.now() - this.data.sessionStartAt
    }
    return elapsed
  }

  private commitMinutes(delta: number): void {
    if (delta <= 0) {
      return
    }
    const today: string = DateUtil.todayString()
    if (this.data.lastActiveDate !== today) {
      this.data.lastActiveDate = today
      this.data.todayMinutes = 0
    }

    const stageBefore: number = this.stage
    this.data.totalMinutes += delta
    this.data.todayMinutes += delta
    if (this.data.todayMinutes >= MODEL_FISH_MINUTES && this.celebratedDay !== today) {
      this.celebratedDay = today
      this.storage.putText(CELEBRATED_DAY_KEY, today)
      this.noticeHandler('今日摸鱼已超 4 小时，真乃吾辈楷模！🫡')
      this.celebrateHandler()
    }
    this.data.coins += delta
    StatsService.recordMinutes(this.data, today, delta)
    this.gainExp(delta)
    this.data.sessionCommittedMinutes = this.sessionCommittedMinutes

    this.recalcStage()
    this.applyDataToView()
    this.checkAchievements()

    if (this.stage > stageBefore) {
      this.noticeHandler(`升级啦！${this.stageIcon} ${this.stageName}`)
    }
    this.save()
    NotificationService.publishTimer(this.timerMinutes, this.stageName, false)

    if (this.data.totalMinutes - this.lastCardRefreshMinute >= 5) {
      this.lastCardRefreshMinute = this.data.totalMinutes
      this.refreshForm()
    }
  }

  private gainExp(minutes: number): void {
    const bonus: number = DecorationCatalog.getTotalBonus(this.data.decorations)
    const raw: number = minutes * (1 + bonus) + this.data.expBonusCarry
    const whole: number = Math.floor(raw)
    this.data.expBonusCarry = raw - whole
    this.data.exp += whole
  }

  private checkAchievements(): void {
    const unlockedNames: string[] = AchievementService.checkAndUnlock(this.data)
    for (let i = 0; i < unlockedNames.length; i++) {
      this.noticeHandler(`🏆 解锁成就「${unlockedNames[i]}」，金币已到账`)
    }
    if (unlockedNames.length > 0) {
      this.applyDataToView()
    }
  }

  private recalcStage(): void {
    const info: StageInfo = LeekStage.getStageInfo(this.data.exp)
    this.stage = info.stage
    this.stageName = info.name
    this.stageIcon = info.icon
    this.nextLevelExp = info.nextLevelExp
    this.progressPercentage = LeekStage.getProgressPercentage(this.data.exp)
    this.data.currentStage = info.stage
  }

  private applyDataToView(): void {
    this.coins = this.data.coins
    this.exp = this.data.exp
    this.totalMinutes = this.data.totalMinutes
    this.todayMinutes = this.data.todayMinutes
    this.lands = this.data.lands
    this.achievements = this.data.achievements.slice()
    this.decorations = this.data.decorations.slice()
    const today: string = DateUtil.todayString()
    const continuous: boolean = this.data.lastSignInDate === today || this.data.lastSignInDate === DateUtil.yesterdayString()
    this.signInDays = continuous ? this.data.signInDays : 0
    this.signedToday = this.data.lastSignInDate === today
    this.recalcStage()
  }

  private resetTodayIfNeeded(): void {
    const today: string = DateUtil.todayString()
    if (this.data.lastActiveDate !== today) {
      this.data.lastActiveDate = today
      this.data.todayMinutes = 0
    }
  }

  private refreshTimerDisplay(): void {
    const elapsedMs: number = this.currentSessionMs()
    this.timerMinutes = Math.floor(elapsedMs / 60000)
    this.timerSeconds = Math.floor(elapsedMs / 1000) % 60
  }

  private updateFunText(): void {
    const texts: string[] = [
      '老板开会中…安全摸鱼指数 95%',
      '检测到领导靠近，危险指数 78%',
      '你的同事正在认真工作，你的韭菜偷偷长高了',
      '继续摸鱼，黄金韭菜正在发芽',
      '认真上班只能赚钱，认真摸鱼才能成为韭皇'
    ]
    const index: number = Math.floor(Math.random() * texts.length)
    this.funText = texts[index]
  }

  private save(): void {
    this.storage.saveUserData(this.data)
  }

  private refreshForm(): void {
    FormService.refreshAll(this.data, this.timerMinutes)
  }
}
