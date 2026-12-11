import { UserViewModel } from '../model/UserViewModel'
import { AchievementProgress, ChartPoint, DecorationItem, LandItem } from '../model/UserData'
import { LeekDisplay } from '../components/LeekDisplay'
import { TimerDisplay } from '../components/TimerDisplay'
import { StatsCard } from '../components/StatsCard'
import { LineChart } from '../components/LineChart'
import { NationalRankingPage } from './NationalRankingPage'
import { NationalRankingService, RANKING_KEY_NAME } from '../model/NationalRanking'
import { LocationService } from '../service/LocationService'
import { common } from '@kit.AbilityKit'
import { StorageService } from '../storage/StorageService'
import { RankingTracker } from '../model/RankingTracker'
import { AdBanner } from '../components/AdBanner'
import { AdSlot } from '../model/AdConfig'
import { ExplosionEffect } from '../components/ExplosionEffect'

const PRIVACY_AGREED_KEY: string = 'privacy_agreed'

@Entry
@ComponentV2
struct Index {
  @Local viewModel: UserViewModel = new UserViewModel()
  @Local currentIndex: number = 0
  @Local nickname: string = ''
  @Local province: string = NationalRankingService.DEFAULT_PROVINCE
  @Local showNicknameDialog: boolean = false
  @Local nicknameInput: string = ''
  @Local rankPenalty: number = 0
  @Local locationOk: boolean = false
  @Local nowTick: number = Date.now()
  @Local showExplosion: boolean = false
  @Local showPrivacyDialog: boolean = false
  @Local showPrivacyDetail: boolean = false
  @Local privacyAgreed: boolean = false
  private locationRequested: boolean = false
  private rankTimerId: number = -1

  async aboutToAppear(): Promise<void> {
    this.viewModel.setNoticeHandler((message: string) => {
      this.getUIContext().getPromptAction().showToast({ message: message, duration: 2000 })
    })
    this.viewModel.setCelebrateHandler(() => {
      this.showExplosion = true
    })
    const context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
    await StorageService.getInstance().init(context)
    const agreed: string = await StorageService.getInstance().getText(PRIVACY_AGREED_KEY)
    if (agreed === '1') {
      this.privacyAgreed = true
      await this.startAfterConsent()
    } else {
      this.showPrivacyDialog = true
    }
  }

  /** 用户同意隐私政策后才初始化数据、申请定位，未同意前不做任何信息收集 */
  async startAfterConsent(): Promise<void> {
    await this.viewModel.initializeData()
    await this.loadRankingProfile()
    this.rankPenalty = RankingTracker.getPenalty()
    this.nowTick = Date.now()
    this.rankTimerId = setInterval(() => {
      this.rankPenalty = RankingTracker.getPenalty()
      this.nowTick = Date.now()
    }, 3000)
  }

  async agreePrivacy(): Promise<void> {
    await StorageService.getInstance().putText(PRIVACY_AGREED_KEY, '1')
    this.privacyAgreed = true
    this.showPrivacyDialog = false
    await this.startAfterConsent()
  }

  disagreePrivacy(): void {
    const context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
    context.terminateSelf()
  }

  /** 定位只在用户同意后、真正用到排行榜时申请一次 */
  ensureLocation(): void {
    if (!this.privacyAgreed || this.locationRequested) {
      return
    }
    this.locationRequested = true
    this.locateProvince()
  }

  aboutToDisappear(): void {
    if (this.rankTimerId >= 0) {
      clearInterval(this.rankTimerId)
      this.rankTimerId = -1
    }
    this.viewModel.destroy()
  }

  async loadRankingProfile(): Promise<void> {
    const storage: StorageService = StorageService.getInstance()
    const savedName: string = await storage.getText(RANKING_KEY_NAME)
    if (savedName.length > 0) {
      this.nickname = savedName
    } else {
      this.nicknameInput = ''
      this.showNicknameDialog = true
    }
  }

  async locateProvince(): Promise<void> {
    const context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
    const located: string | null = await LocationService.locateProvince(context)
    if (located !== null) {
      this.province = located
      this.locationOk = true
    } else {
      this.province = NationalRankingService.DEFAULT_PROVINCE
      this.locationOk = false
    }
  }

  async confirmNickname(): Promise<void> {
    const typed: string = this.nicknameInput.trim()
    const name: string = typed.length > 0 ? typed : NationalRankingService.randomNickname()
    this.nickname = name
    this.showNicknameDialog = false
    await StorageService.getInstance().putText(RANKING_KEY_NAME, name)
  }

  build() {
    Stack() {
      this.buildMain()

      if (this.showNicknameDialog) {
        this.buildNicknameDialog()
      }

      if (this.showExplosion) {
        ExplosionEffect({
          onFinish: () => {
            this.showExplosion = false
          }
        })
      }

      if (this.showPrivacyDialog) {
        this.buildPrivacyDialog()
      }

      if (this.showPrivacyDetail) {
        this.buildPrivacyDetail()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  privacyPolicyText() {
    Column({ space: 10 }) {
      Text('一、我们收集和使用的信息')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
      Text('1. 大致位置：在你同意并授权后，用于判断你所在省份，在排行榜高亮显示你所在地区。位置只在本机使用，不上传，不保存历史记录。你可以拒绝授权，拒绝后排行榜默认显示北京，其他功能不受影响。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text('2. 昵称：仅保存在你的设备本地，只用于排行榜展示。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text('3. 摸鱼记录：摸鱼时长、日期等使用记录只保存在你的设备上，用于计算时长和名次。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text('4. 提醒：使用系统代理提醒能力，在你设置的时间发出提醒，提醒内容仅保存在本地。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('二、关于排行榜')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('全国排名和各省市排行为应用内本地生成的模拟数据，用于娱乐，不代表真实用户排名，也不涉及其他用户的个人信息。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('三、网络权限')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('本应用申请网络权限，仅用于系统服务将位置转换为地区名称等必要场景，不会通过网络上传你的个人信息。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('四、我们不做的事')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('不会向第三方出售或共享你的个人信息；不接入第三方统计工具；不收集你的姓名、手机号、通讯录、照片等信息。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('五、权限管理')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('你可以在系统设置中随时关闭定位和通知相关权限，关闭后对应功能无法使用，其他功能不受影响。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('六、数据的保存与删除')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('所有数据保存在你的设备本地。卸载本应用，或在系统设置中清除应用数据，即可删除全部数据。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('七、未成年人保护')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('本应用不收集个人身份信息。未成年人使用前，建议在监护人指导下进行。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Text('八、政策更新')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .width('100%')
        .margin({ top: 6 })
      Text('如本政策有变化，我们会在本页面更新并修改更新日期。')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  buildPrivacyDialog() {
    Column() {
      Column({ space: 12 }) {
        Text('隐私政策与权限说明')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_green'))
          .width('100%')

        Text('为了在排行榜高亮你所在地区，本应用会在你同意后申请大致位置权限。位置只在本机使用，不上传。你可以在下方阅读完整说明后选择是否同意。')
          .fontSize(13)
          .fontColor($r('app.color.text_primary'))
          .width('100%')

        Scroll() {
          this.privacyPolicyText()
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.TopStart)

        Row({ space: 10 }) {
          Button('不同意')
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .backgroundColor($r('app.color.btn_disabled_bg'))
            .fontColor($r('app.color.btn_disabled_text'))
            .borderRadius(22)
            .onClick(() => {
              this.disagreePrivacy()
            })

          Button('同意并继续')
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .backgroundColor($r('app.color.btn_green_bg'))
            .fontColor($r('app.color.text_on_color'))
            .borderRadius(22)
            .onClick(() => {
              this.agreePrivacy()
            })
        }
        .width('100%')
      }
      .width('90%')
      .height('78%')
      .padding(20)
      .backgroundColor($r('app.color.card_bg'))
      .borderRadius(20)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.mask_bg'))
  }

  @Builder
  buildPrivacyDetail() {
    Column() {
      Column({ space: 12 }) {
        Row() {
          Text('隐私政策')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_green'))

          Blank()

          Text('关闭')
            .fontSize(15)
            .fontColor($r('app.color.text_green'))
            .height(40)
            .padding({ left: 12, right: 12 })
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.showPrivacyDetail = false
            })
        }
        .width('100%')

        Scroll() {
          this.privacyPolicyText()
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Auto)
    .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.TopStart)
      }
      .width('90%')
      .height('80%')
      .padding(20)
      .backgroundColor($r('app.color.card_bg'))
      .borderRadius(20)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.mask_bg'))
  }

  @Builder
  buildNicknameDialog() {
    Column() {
      Column({ space: 16 }) {
        Text('给自己起个昵称吧')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_green'))

        Text('昵称只会在排行榜里显示，不填写将随机生成')
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))

        TextInput({ placeholder: '请输入昵称（可不填）', text: this.nicknameInput })
          .maxLength(12)
          .onChange((value: string) => {
            this.nicknameInput = value
          })

        Button('确定')
          .width('100%')
          .backgroundColor($r('app.color.btn_green_bg'))
          .onClick(() => {
            this.confirmNickname()
          })
      }
      .width('80%')
      .padding(24)
      .backgroundColor($r('app.color.card_bg'))
      .borderRadius(20)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.mask_bg'))
  }

  @Builder
  buildMain() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          this.buildHomePage()
        }
        .tabBar(this.tabBuilder('首页', 0))

        TabContent() {
          this.buildStatsPage()
        }
        .tabBar(this.tabBuilder('统计', 1))

        TabContent() {
          this.buildAchievementsPage()
        }
        .tabBar(this.tabBuilder('成就', 2))

        TabContent() {
          this.buildShopPage()
        }
        .tabBar(this.tabBuilder('商店', 3))

        TabContent() {
          this.buildRankingPage()
        }
        .tabBar(this.tabBuilder('排行', 4))
      }
      .width('100%')
      .height('100%')
      .barHeight(56)
      .scrollable(false)
      .onChange((index: number) => {
        this.currentIndex = index
        if (index === 4) {
          this.ensureLocation()
        }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_bg'))
  }

  @Builder
  tabBuilder(title: string, index: number) {
    Column({ space: 2 }) {
      Text(title)
        .fontSize(13)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentIndex === index ? $r('app.color.text_green') : $r('app.color.text_secondary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildHomePage() {
    Scroll() {
      Column({ space: 16 }) {
        Row() {
          Column({ space: 4 }) {
            Text('摸鱼养韭菜')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_green'))

            Text('认真上班只能赚钱，认真摸鱼才能成为韭皇')
              .fontSize(11)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Column({ space: 2 }) {
            Text(`💰 ${this.viewModel.coins}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_orange'))

            Text(this.viewModel.stageName)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')

        LeekDisplay({
          leekIcon: this.viewModel.stageIcon,
          leekName: this.viewModel.stageName,
          leekExp: this.viewModel.exp,
          nextLevelExp: this.viewModel.nextLevelExp,
          progressPercentage: this.viewModel.progressPercentage,
          stage: this.viewModel.stage
        })

        TimerDisplay({
          minutes: this.viewModel.timerMinutes,
          seconds: this.viewModel.timerSeconds,
          isRunning: this.viewModel.isTimerRunning,
          sessionActive: this.viewModel.sessionActive,
          funText: this.viewModel.funText,
          onStart: () => this.viewModel.startTimer(),
          onPause: () => this.viewModel.pauseTimer(),
          onResume: () => this.viewModel.resumeTimer(),
          onStop: () => this.viewModel.stopTimer()
        })

        StatsCard({
          coins: this.viewModel.coins,
          todayMinutes: this.viewModel.todayMinutes,
          totalText: this.viewModel.getTotalHoursText(),
          signedToday: this.viewModel.signedToday,
          signInDays: this.viewModel.signInDays,
          onSignIn: () => {
            const result = this.viewModel.dailySignIn()
            this.getUIContext().getPromptAction().showToast({ message: result.message, duration: 2000 })
          }
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  buildStatsPage() {
    Scroll() {
      Column({ space: 14 }) {
        Text('摸鱼统计')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_green'))
          .width('100%')
          .padding({ top: 12, bottom: 4 })

        this.statSection('每日摸鱼', '最近 7 天', this.viewModel.getDailyChart(), '#4CAF50')
        this.statSection('每周摸鱼', '最近 6 周', this.viewModel.getWeeklyChart(), '#2196F3')
        this.statSection('每月摸鱼', '最近 6 个月', this.viewModel.getMonthlyChart(), '#FF9800')
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  statSection(title: string, subtitle: string, points: ChartPoint[], color: string) {
    Column({ space: 8 }) {
      Row() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text(subtitle)
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      LineChart({ points: points, lineColor: color })
    }
    .width('100%')
  }

  @Builder
  buildAchievementsPage() {
    Scroll() {
      Column({ space: 10 }) {
        Text('成就殿堂')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_green'))
          .width('100%')
          .padding({ top: 12, bottom: 4 })

        ForEach(this.viewModel.getAchievementProgress(), (item: AchievementProgress) => {
          Row({ space: 12 }) {
            Text(item.unlocked ? '🏆' : '🔒')
              .fontSize(28)

            Column({ space: 6 }) {
              Row() {
                Text(item.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(item.unlocked ? $r('app.color.text_green') : $r('app.color.text_secondary'))

                Blank()

                Text(`+${item.reward}金币`)
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_orange_deep'))
              }
              .width('100%')

              Text(item.description)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))

              Progress({ value: item.progress * 100, total: 100 })
                .color(item.unlocked ? '#4CAF50' : '#CFD8DC')
                .backgroundColor($r('app.color.progress_bg'))
                .width('100%')
                .height(6)
                .borderRadius(3)
            }
            .layoutWeight(1)
          }
          .width('100%')
          .padding(14)
          .backgroundColor(item.unlocked ? $r('app.color.unlocked_card_bg') : $r('app.color.card_bg'))
          .borderRadius(14)
        }, (item: AchievementProgress) => `${item.id}_${item.unlocked}_${Math.round(item.progress * 100)}`)
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  buildShopPage() {
    Scroll() {
      Column({ space: 10 }) {
        Text('韭菜商店')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_green'))
          .width('100%')
          .padding({ top: 12, bottom: 4 })

        Row() {
          Text('我的金币')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))

          Blank()

          Text(`💰 ${this.viewModel.coins}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_orange'))
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.coin_card_bg'))
        .borderRadius(14)

        AdBanner({ slot: AdSlot.SHOP_TOP })

        Text('土地')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .padding({ top: 8 })

        ForEach(this.viewModel.getLandItems(), (land: LandItem) => {
          Row({ space: 10 }) {
            Text('🟩')
              .fontSize(24)

            Text(`第 ${land.index + 1} 块土地`)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)

            Blank()

            if (land.owned) {
              Text('已拥有')
                .fontSize(12)
                .fontColor($r('app.color.text_green'))
            } else if (land.index === this.viewModel.lands) {
              Button(`解锁 ${land.price} 金币`)
                .height(32)
                .fontSize(12)
                .backgroundColor(this.viewModel.coins >= land.price ? $r('app.color.btn_orange_bg') : $r('app.color.btn_disabled_bg'))
                .fontColor(this.viewModel.coins >= land.price ? $r('app.color.text_on_color') : $r('app.color.btn_disabled_text'))
                .borderRadius(16)
                .enabled(this.viewModel.coins >= land.price)
                .onClick(() => {
                  this.viewModel.purchaseNextLand()
                })
            } else {
              Text('先解锁前一块')
                .fontSize(12)
                .fontColor($r('app.color.text_hint'))
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor($r('app.color.card_bg'))
          .borderRadius(14)
        }, (land: LandItem) => `${land.index}_${land.owned}_${land.price}_${this.viewModel.lands === land.index ? 1 : 0}_${this.viewModel.coins >= land.price ? 1 : 0}`)

        Text('装饰')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .padding({ top: 8 })

        ForEach(this.viewModel.getDecorationItems(), (item: DecorationItem) => {
          Row({ space: 10 }) {
            Text(item.icon)
              .fontSize(26)

            Column({ space: 3 }) {
              Text(item.name)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)

              Text(`成长速度 +${Math.round(item.speedBoost * 100)}%`)
                .fontSize(12)
                .fontColor($r('app.color.text_green'))
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            if (item.owned) {
              Text('已拥有')
                .fontSize(12)
                .fontColor($r('app.color.text_green'))
            } else {
              Button(`${item.price} 金币`)
                .height(32)
                .fontSize(12)
                .backgroundColor(this.viewModel.coins >= item.price ? $r('app.color.btn_orange_bg') : $r('app.color.btn_disabled_bg'))
                .fontColor(this.viewModel.coins >= item.price ? $r('app.color.text_on_color') : $r('app.color.btn_disabled_text'))
                .borderRadius(16)
                .enabled(this.viewModel.coins >= item.price)
                .onClick(() => {
                  this.viewModel.purchaseDecoration(item.id)
                })
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor($r('app.color.card_bg'))
          .borderRadius(14)
        }, (item: DecorationItem) => `${item.id}_${item.owned}_${this.viewModel.coins >= item.price ? 1 : 0}`)

        AdBanner({ slot: AdSlot.SHOP_BOTTOM })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  buildRankingPage() {
    NationalRankingPage({
      nickname: this.nickname,
      province: this.province,
      locationOk: this.locationOk,
      nowTick: this.nowTick,
      todayMinutes: this.viewModel.todayMinutes,
      rankPenalty: this.rankPenalty,
      onEditNickname: () => {
        this.nicknameInput = this.nickname
        this.showNicknameDialog = true
      },
      onRelocate: () => {
        this.ensureLocation()
      },
      onOpenPrivacy: () => {
        this.showPrivacyDetail = true
      }
    })
  }
}
