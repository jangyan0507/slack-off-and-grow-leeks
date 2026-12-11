/**
 * 数据模型与静态配置。
 * 所有数值均使用整数（分钟 / 金币 / 经验），避免浮点误差。
 */

export interface StageInfo {
  stage: number
  name: string
  icon: string
  nextLevelExp: number
}

export interface DecorationInfo {
  id: string
  name: string
  icon: string
  /** 成长速度加成，累加计算，例如 0.05 表示 +5% */
  speedBoost: number
  price: number
}

export interface AchievementDef {
  id: string
  name: string
  description: string
  reward: number
  /** 目标值：metric 为 minutes 时单位是分钟，为 stage 时是阶段序号 */
  target: number
  /** minutes | stage */
  metric: string
}

export interface AchievementProgress {
  id: string
  name: string
  description: string
  reward: number
  unlocked: boolean
  progress: number
}

export interface SignInResult {
  success: boolean
  reward: number
  message: string
}

export interface LandItem {
  index: number
  price: number
  owned: boolean
}

export interface DecorationItem {
  id: string
  name: string
  icon: string
  speedBoost: number
  price: number
  owned: boolean
}

export interface DailyStat {
  /** yyyy-MM-dd */
  date: string
  minutes: number
}

/** 折线图上的一个点 */
export interface ChartPoint {
  label: string
  value: number
}

/**
 * 本地存档结构。
 * 注意：JSON.parse 得到的是普通对象，读取后需要通过 StorageService 归一化补齐默认值。
 */
export interface UserData {
  totalMinutes: number
  todayMinutes: number
  coins: number
  exp: number
  currentStage: number
  lands: number
  achievements: string[]
  decorations: string[]
  /** 上一次签到日期 yyyy-MM-dd，空字符串表示从未签到 */
  lastSignInDate: string
  /** 上一次活跃日期，用于跨天重置 todayMinutes */
  lastActiveDate: string
  signInDays: number
  timerRunning: boolean
  /** 当前计时片段的开始时间戳（毫秒），0 表示未运行 */
  sessionStartAt: number
  /** 当前会话中，暂停前已经累计的毫秒数 */
  sessionElapsedMs: number
  /** 当前会话中已经结算进 totalMinutes 的分钟数 */
  sessionCommittedMinutes: number
  /** 装饰品加速产生的不足 1 点经验的小数进位 */
  expBonusCarry: number
  /** 按天记录的摸鱼分钟数，用于日/周/月统计折线图 */
  dailyStats: DailyStat[]
  lastUpdated: number
}

export class LeekStage {
  static readonly SEED: number = 0
  static readonly SPROUT: number = 1
  static readonly MATURE: number = 2
  static readonly GOLD: number = 3
  static readonly KING: number = 4

  static getStageInfo(exp: number): StageInfo {
    if (exp < 100) {
      return { stage: LeekStage.SEED, name: '种子', icon: '🌱', nextLevelExp: 100 }
    } else if (exp < 500) {
      return { stage: LeekStage.SPROUT, name: '幼苗', icon: '🌿', nextLevelExp: 500 }
    } else if (exp < 2000) {
      return { stage: LeekStage.MATURE, name: '成熟韭菜', icon: '☘️', nextLevelExp: 2000 }
    } else if (exp < 10000) {
      return { stage: LeekStage.GOLD, name: '黄金韭菜', icon: '✨', nextLevelExp: 10000 }
    }
    return { stage: LeekStage.KING, name: '韭皇', icon: '👑', nextLevelExp: 10000 }
  }

  static getProgressPercentage(exp: number): number {
    const info: StageInfo = LeekStage.getStageInfo(exp)
    if (info.stage === LeekStage.KING) {
      return 100
    }
    const prevExp: number = LeekStage.getPrevStageExp(info.stage)
    const nextExp: number = info.nextLevelExp
    if (nextExp <= prevExp) {
      return 100
    }
    let percent: number = Math.round(((exp - prevExp) / (nextExp - prevExp)) * 100)
    if (percent < 0) {
      percent = 0
    }
    if (percent > 100) {
      percent = 100
    }
    return percent
  }

  static getPrevStageExp(stage: number): number {
    const thresholds: number[] = [0, 100, 500, 2000, 10000]
    if (stage <= 0) {
      return 0
    }
    if (stage >= thresholds.length) {
      return thresholds[thresholds.length - 1]
    }
    return thresholds[stage]
  }
}

export class Land {
  static readonly PRICES: number[] = [0, 500, 2000, 5000, 10000]

  static getLandPrice(index: number): number {
    if (index < 0 || index >= Land.PRICES.length) {
      return 0
    }
    return Land.PRICES[index]
  }

  static getMaxLands(): number {
    return Land.PRICES.length
  }

  static getNextLandPrice(ownedLands: number): number {
    if (ownedLands >= Land.getMaxLands()) {
      return 0
    }
    return Land.getLandPrice(ownedLands)
  }
}

export class DecorationCatalog {
  static readonly DESK: string = 'desk'
  static readonly COFFEE: string = 'coffee'
  static readonly MAGIC_TOOL: string = 'magic_tool'

  static readonly ALL: DecorationInfo[] = [
    { id: 'desk', name: '办公桌', icon: '🪑', speedBoost: 0.05, price: 200 },
    { id: 'coffee', name: '咖啡机', icon: '☕', speedBoost: 0.10, price: 1000 },
    { id: 'magic_tool', name: '摸鱼神器', icon: '🎮', speedBoost: 0.20, price: 5000 }
  ]

  static getAll(): DecorationInfo[] {
    return DecorationCatalog.ALL
  }

  static getById(id: string): DecorationInfo | undefined {
    for (let i = 0; i < DecorationCatalog.ALL.length; i++) {
      if (DecorationCatalog.ALL[i].id === id) {
        return DecorationCatalog.ALL[i]
      }
    }
    return undefined
  }

  /** 成长速度加成，累加：办公桌 +5%、咖啡机 +10%、摸鱼神器 +20% */
  static getTotalBonus(decorations: string[]): number {
    let bonus: number = 0
    for (let i = 0; i < decorations.length; i++) {
      const info: DecorationInfo | undefined = DecorationCatalog.getById(decorations[i])
      if (info !== undefined) {
        bonus += info.speedBoost
      }
    }
    return bonus
  }
}

export class AchievementCatalog {
  static readonly NEWBIE: string = 'newbie'
  static readonly VETERAN: string = 'veteran'
  static readonly OIL_MASTER: string = 'oil_master'
  static readonly LEEK_KING: string = 'leek_king'
  static readonly KING_BORN: string = 'king_born'

  static readonly ALL: AchievementDef[] = [
    {
      id: 'newbie',
      name: '初级摸鱼人',
      description: '累计摸鱼 1 小时',
      reward: 100,
      target: 60,
      metric: 'minutes'
    },
    {
      id: 'veteran',
      name: '摸鱼达人',
      description: '累计摸鱼 10 小时',
      reward: 500,
      target: 600,
      metric: 'minutes'
    },
    {
      id: 'oil_master',
      name: '老油条',
      description: '累计摸鱼 100 小时',
      reward: 1000,
      target: 6000,
      metric: 'minutes'
    },
    {
      id: 'leek_king',
      name: '韭菜王',
      description: '解锁黄金韭菜',
      reward: 2000,
      target: LeekStage.GOLD,
      metric: 'stage'
    },
    {
      id: 'king_born',
      name: '韭皇降世',
      description: '解锁韭皇',
      reward: 10000,
      target: LeekStage.KING,
      metric: 'stage'
    }
  ]

  static getAll(): AchievementDef[] {
    return AchievementCatalog.ALL
  }
}
