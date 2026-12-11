import {
  AchievementCatalog,
  AchievementDef,
  AchievementProgress,
  LeekStage,
  StageInfo,
  UserData
} from '../model/UserData'

export class AchievementService {
  /**
   * 检查并解锁成就。会直接修改 userData（金币 + 成就列表）。
   * @returns 本次新解锁的成就名称，便于 UI 弹出提示
   */
  static checkAndUnlock(userData: UserData): string[] {
    const unlockedNames: string[] = []
    const all: AchievementDef[] = AchievementCatalog.getAll()

    for (let i = 0; i < all.length; i++) {
      const def: AchievementDef = all[i]
      if (userData.achievements.indexOf(def.id) >= 0) {
        continue
      }

      let current: number = 0
      if (def.metric === 'minutes') {
        current = userData.totalMinutes
      } else {
        const stageInfo: StageInfo = LeekStage.getStageInfo(userData.exp)
        current = stageInfo.stage
      }

      if (current >= def.target) {
        userData.achievements.push(def.id)
        userData.coins += def.reward
        unlockedNames.push(def.name)
      }
    }

    return unlockedNames
  }

  /**
   * 供 ViewModel 调用时传入 @Trace 字段，保证 ArkUI V2 能建立依赖并实时刷新。
   */
  static getProgress(exp: number, totalMinutes: number, achievements: string[]): AchievementProgress[] {
    const result: AchievementProgress[] = []
    const all: AchievementDef[] = AchievementCatalog.getAll()
    const stageInfo: StageInfo = LeekStage.getStageInfo(exp)

    for (let i = 0; i < all.length; i++) {
      const def: AchievementDef = all[i]
      let current: number = 0
      if (def.metric === 'minutes') {
        current = totalMinutes
      } else {
        current = stageInfo.stage
      }

      let progress: number = def.target > 0 ? current / def.target : 0
      if (progress > 1) {
        progress = 1
      }
      if (progress < 0) {
        progress = 0
      }

      result.push({
        id: def.id,
        name: def.name,
        description: def.description,
        reward: def.reward,
        unlocked: achievements.indexOf(def.id) >= 0,
        progress: progress
      })
    }
    return result
  }
}
