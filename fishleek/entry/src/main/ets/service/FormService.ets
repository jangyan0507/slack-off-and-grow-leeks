import { formBindingData, formInfo, formProvider } from '@kit.FormKit'
import { LeekStage, StageInfo, UserData } from '../model/UserData'

export interface CardData {
  stageName: string
  stageIcon: string
  todayMinutes: number
  totalHours: number
  coins: number
  progress: number
  exp: number
  nextLevelExp: number
  isRunning: boolean
  runningMinutes: number
  updateTime: string
}

/**
 * 把最新状态同步到桌面服务卡片。
 * 没有添加卡片时 getPublishedFormInfos 返回空数组，不会报错。
 */
export class FormService {
  static async refreshAll(userData: UserData, sessionMinutes: number): Promise<void> {
    try {
      const forms: formInfo.RunningFormInfo[] = await formProvider.getPublishedRunningFormInfos()
      if (forms.length === 0) {
        return
      }

      const data: CardData = FormService.buildCardData(userData, Math.max(sessionMinutes, FormService.getSessionMinutes(userData)))
      const bindingData: formBindingData.FormBindingData = formBindingData.createFormBindingData(data)

      for (let i = 0; i < forms.length; i++) {
        try {
          await formProvider.updateForm(forms[i].formId, bindingData)
        } catch (err) {
          console.error(`Failed to update form ${forms[i].formId}: ${JSON.stringify(err)}`)
        }
      }
    } catch (err) {
      console.error(`Failed to refresh forms: ${JSON.stringify(err)}`)
    }
  }

  static getSessionMinutes(userData: UserData): number {
    let elapsedMs: number = userData.sessionElapsedMs
    if (userData.sessionStartAt > 0) {
      elapsedMs += Date.now() - userData.sessionStartAt
    }
    return Math.floor(elapsedMs / 60000)
  }

  static buildCardData(userData: UserData, sessionMinutes: number): CardData {
    const stageInfo: StageInfo = LeekStage.getStageInfo(userData.exp)
    return {
      stageName: stageInfo.name,
      stageIcon: stageInfo.icon,
      todayMinutes: userData.todayMinutes,
      totalHours: Math.floor(userData.totalMinutes / 60),
      coins: userData.coins,
      progress: LeekStage.getProgressPercentage(userData.exp),
      exp: userData.exp,
      nextLevelExp: stageInfo.nextLevelExp,
      isRunning: userData.timerRunning,
      runningMinutes: sessionMinutes,
      updateTime: FormService.nowText()
    }
  }

  private static nowText(): string {
    const date: Date = new Date()
    const hour: string = date.getHours() < 10 ? `0${date.getHours()}` : `${date.getHours()}`
    const minute: string = date.getMinutes() < 10 ? `0${date.getMinutes()}` : `${date.getMinutes()}`
    return `${hour}:${minute}`
  }
}
