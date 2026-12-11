/**
 * 高频使用策略
 */
export interface DailyChallenge {
  id: string
  name: string
  description: string
  targetMinutes: number
  reward: number
  progress: number
  completed: boolean
}

export interface RandomReward {
  id: string
  type: string // 'coins' | 'exp' | 'discount' | 'decoration'
  name: string
  description: string
  reward: number
  probability: number
}

export interface LeaderboardEntry {
  rank: number
  userId: string
  userName: string
  value: number
  isCurrentUser: boolean
}

export class HighFrequencyStrategy {
  // 每日挑战
  static getDailyChallenges(): DailyChallenge[] {
    const challenges: DailyChallenge[] = [
      {
        id: 'daily_30min',
        name: '每日30分钟',
        description: '今日摸鱼30分钟',
        targetMinutes: 30,
        reward: 100,
        progress: 0,
        completed: false
      },
      {
        id: 'daily_60min',
        name: '每日60分钟',
        description: '今日摸鱼60分钟',
        targetMinutes: 60,
        reward: 300,
        progress: 0,
        completed: false
      },
      {
        id: 'daily_120min',
        name: '每日120分钟',
        description: '今日摸鱼120分钟',
        targetMinutes: 120,
        reward: 800,
        progress: 0,
        completed: false
      }
    ]
    return challenges
  }

  // 随机奖励系统
  static triggerRandomReward(): RandomReward | null {
    const random = Math.random()

    // 2% 概率获得宝箱
    if (random < 0.02) {
      const coins = 50 + Math.floor(Math.random() * 450)
      return {
        id: 'treasure',
        type: 'coins',
        name: '💰 发现宝箱！',
        description: `获得 ${coins} 金币`,
        reward: coins,
        probability: 0.02
      }
    }

    // 1% 概率经验翻倍
    if (random < 0.03) {
      return {
        id: 'exp_double',
        type: 'exp',
        name: '✨ 幸运时刻！',
        description: '接下来30秒经验翻倍',
        reward: 2,
        probability: 0.01
      }
    }

    // 0.5% 概率获得装饰品
    if (random < 0.035) {
      return {
        id: 'mystery_decoration',
        type: 'decoration',
        name: '🎁 神秘装饰品！',
        description: '获得一个随机装饰品',
        reward: 1,
        probability: 0.005
      }
    }

    return null
  }

  // 计算每日挑战进度
  static updateChallengeProgress(challenges: DailyChallenge[], todayMinutes: number): DailyChallenge[] {
    return challenges.map(challenge => ({
      ...challenge,
      progress: Math.min(todayMinutes, challenge.targetMinutes),
      completed: todayMinutes >= challenge.targetMinutes
    }))
  }

  // 获取激励文案
  static getMotivationalText(todayMinutes: number): string {
    const texts = [
      '继续摸鱼，你正在破纪录！',
      '韭菜在开心地长高呢',
      '老板还没靠近，继续吧！',
      '你距离韭皇只差一步了',
      '摸鱼是艺术，你是艺术家',
      '认真摸鱼，才能成为韭皇',
      '今天的摸鱼不能少',
      '你的韭菜在等你回来'
    ]
    return texts[Math.floor(Math.random() * texts.length)]
  }
}
