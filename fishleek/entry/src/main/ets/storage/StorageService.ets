import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { DailyStat, UserData } from '../model/UserData'
import { DateUtil } from '../utils/DateUtil'

const PREFERENCES_NAME: string = 'fishleek_data'
const USER_DATA_KEY: string = 'user_data'

export class StorageService {
  private static instance: StorageService | null = null
  private preferencesStore: preferences.Preferences | null = null

  private constructor() {
  }

  static getInstance(): StorageService {
    if (StorageService.instance === null) {
      StorageService.instance = new StorageService()
    }
    return StorageService.instance
  }

  async init(context: common.BaseContext): Promise<void> {
    if (this.preferencesStore !== null) {
      return
    }
    try {
      this.preferencesStore = await preferences.getPreferences(context, PREFERENCES_NAME)
    } catch (err) {
      console.error(`Failed to init preferences: ${JSON.stringify(err)}`)
    }
  }

  async getUserData(): Promise<UserData> {
    if (this.preferencesStore === null) {
      return StorageService.createDefaultUserData()
    }
    try {
      const value: preferences.ValueType = await this.preferencesStore.get(USER_DATA_KEY, '')
      const text: string = typeof value === 'string' ? value : ''
      if (text.length > 0) {
        const parsed: UserData = JSON.parse(text) as UserData
        return StorageService.normalizeUserData(parsed)
      }
    } catch (err) {
      console.error(`Failed to read user data: ${JSON.stringify(err)}`)
    }
    return StorageService.createDefaultUserData()
  }

  async saveUserData(data: UserData): Promise<void> {
    if (this.preferencesStore === null) {
      return
    }
    try {
      data.lastUpdated = Date.now()
      await this.preferencesStore.put(USER_DATA_KEY, JSON.stringify(data))
      await this.preferencesStore.flush()
    } catch (err) {
      console.error(`Failed to save user data: ${JSON.stringify(err)}`)
    }
  }

  async getText(key: string): Promise<string> {
    if (this.preferencesStore === null) {
      return ''
    }
    try {
      const value: preferences.ValueType = await this.preferencesStore.get(key, '')
      return typeof value === 'string' ? value : ''
    } catch (err) {
      console.error(`Failed to read ${key}: ${JSON.stringify(err)}`)
    }
    return ''
  }

  async putText(key: string, value: string): Promise<void> {
    if (this.preferencesStore === null) {
      return
    }
    try {
      await this.preferencesStore.put(key, value)
      await this.preferencesStore.flush()
    } catch (err) {
      console.error(`Failed to save ${key}: ${JSON.stringify(err)}`)
    }
  }

  static createDefaultUserData(): UserData {
    return {
      totalMinutes: 0,
      todayMinutes: 0,
      coins: 0,
      exp: 0,
      currentStage: 0,
      lands: 1,
      achievements: [],
      decorations: [],
      lastSignInDate: '',
      lastActiveDate: DateUtil.todayString(),
      signInDays: 0,
      timerRunning: false,
      sessionStartAt: 0,
      sessionElapsedMs: 0,
      sessionCommittedMinutes: 0,
      expBonusCarry: 0,
      dailyStats: [],
      lastUpdated: Date.now()
    }
  }

  private static normalizeUserData(parsed: UserData): UserData {
    const data: UserData = StorageService.createDefaultUserData()
    if (typeof parsed.totalMinutes === 'number') {
      data.totalMinutes = parsed.totalMinutes
    }
    if (typeof parsed.todayMinutes === 'number') {
      data.todayMinutes = parsed.todayMinutes
    }
    if (typeof parsed.coins === 'number') {
      data.coins = parsed.coins
    }
    if (typeof parsed.exp === 'number') {
      data.exp = parsed.exp
    }
    if (typeof parsed.currentStage === 'number') {
      data.currentStage = parsed.currentStage
    }
    if (typeof parsed.lands === 'number' && parsed.lands >= 1) {
      data.lands = parsed.lands
    }
    if (Array.isArray(parsed.achievements)) {
      data.achievements = parsed.achievements
    }
    if (Array.isArray(parsed.decorations)) {
      data.decorations = parsed.decorations
    }
    if (typeof parsed.lastSignInDate === 'string') {
      data.lastSignInDate = parsed.lastSignInDate
    }
    if (typeof parsed.lastActiveDate === 'string') {
      data.lastActiveDate = parsed.lastActiveDate
    }
    if (typeof parsed.signInDays === 'number') {
      data.signInDays = parsed.signInDays
    }
    if (typeof parsed.timerRunning === 'boolean') {
      data.timerRunning = parsed.timerRunning
    }
    if (typeof parsed.sessionStartAt === 'number') {
      data.sessionStartAt = parsed.sessionStartAt
    }
    if (typeof parsed.sessionElapsedMs === 'number') {
      data.sessionElapsedMs = parsed.sessionElapsedMs
    }
    if (typeof parsed.sessionCommittedMinutes === 'number') {
      data.sessionCommittedMinutes = parsed.sessionCommittedMinutes
    }
    if (typeof parsed.expBonusCarry === 'number') {
      data.expBonusCarry = parsed.expBonusCarry
    }
    if (Array.isArray(parsed.dailyStats)) {
      const list: DailyStat[] = []
      for (let i = 0; i < parsed.dailyStats.length; i++) {
        const item: DailyStat = parsed.dailyStats[i]
        if (typeof item.date === 'string' && typeof item.minutes === 'number') {
          list.push({ date: item.date, minutes: item.minutes })
        }
      }
      data.dailyStats = list
    }
    // 兼容旧存档：有今日分钟数但没有历史记录时，补一条今天的记录
    if (data.dailyStats.length === 0 && data.todayMinutes > 0) {
      data.dailyStats.push({ date: data.lastActiveDate, minutes: data.todayMinutes })
    }
    return data
  }
}
