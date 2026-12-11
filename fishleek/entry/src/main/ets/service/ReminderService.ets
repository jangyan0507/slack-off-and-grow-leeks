import { reminderAgentManager } from '@kit.BackgroundTasksKit'

const REMINDER_COUNT: number = 6
const TWO_HOURS_SECONDS: number = 2 * 60 * 60

/**
 * 每 2 小时提醒一次“韭菜饿了”。
 * ReminderAgent 的倒计时提醒是一次性的，这里一次排 6 个（覆盖 12 小时），
 * 应用再次启动时会检查已有提醒，避免重复创建。
 */
export class ReminderService {
  static async scheduleIfNeeded(): Promise<void> {
    try {
      const existing: reminderAgentManager.ReminderRequest[] = await reminderAgentManager.getValidReminders()
      if (existing.length > 0) {
        return
      }

      for (let i = 0; i < REMINDER_COUNT; i++) {
        const request: reminderAgentManager.ReminderRequestTimer = {
          reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
          triggerTimeInSeconds: TWO_HOURS_SECONDS * (i + 1),
          title: '韭菜饿了',
          content: '回来摸鱼吧，韭皇之路不能停',
          expiredContent: '你的韭菜已经饿晕了',
          notificationId: 2000 + i,
          wantAgent: {
            pkgName: 'com.you.fishleek',
            abilityName: 'EntryAbility'
          }
        }
        await reminderAgentManager.publishReminder(request)
      }
    } catch (err) {
      console.error(`Failed to schedule reminders: ${JSON.stringify(err)}`)
    }
  }
}
