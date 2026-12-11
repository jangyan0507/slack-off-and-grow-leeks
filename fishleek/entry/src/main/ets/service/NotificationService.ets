import { notificationManager } from '@kit.NotificationKit'
import { common } from '@kit.AbilityKit'

const TIMER_NOTIFICATION_ID: number = 1001
const BOSS_ALERT_NOTIFICATION_ID: number = 1002
const CONTEXT_KEY: string = 'abilityContext'

/**
 * 计时期间的常驻通知，锁屏上可以看到“正在摸鱼 · 已持续 N 分钟”。
 * 说明：HarmonyOS 的正式“实况窗”需要系统侧开通白名单，
 * 这里用常驻通知提供等价的锁屏计时展示能力。
 */
export class NotificationService {
  static async ensureEnabled(): Promise<void> {
    try {
      const context: common.UIAbilityContext | undefined = AppStorage.get<common.UIAbilityContext>(CONTEXT_KEY)
      if (context === undefined) {
        return
      }
      try {
        await notificationManager.addSlot(notificationManager.SlotType.SERVICE_INFORMATION)
      } catch (slotErr) {
        console.warn(`Failed to add notification slot: ${JSON.stringify(slotErr)}`)
      }
      const enabled: boolean = notificationManager.isNotificationEnabledSync()
      if (!enabled) {
        await notificationManager.requestEnableNotification(context)
      }
    } catch (err) {
      console.error(`Failed to enable notification: ${JSON.stringify(err)}`)
    }
  }

  static async publishTimer(minutes: number, stageName: string, paused: boolean): Promise<void> {
    try {
      const title: string = paused ? '摸鱼已暂停' : '正在摸鱼'
      const text: string = paused
        ? `已暂停在 ${minutes} 分钟，韭菜还在等你`
        : `已持续 ${minutes} 分钟 · ${stageName}正在生长`

      const request: notificationManager.NotificationRequest = {
        id: TIMER_NOTIFICATION_ID,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: title,
            text: text,
            additionalText: '摸鱼养韭菜'
          }
        },
        notificationSlotType: notificationManager.SlotType.SERVICE_INFORMATION,
        isOngoing: !paused,
        isUnremovable: false,
        tapDismissed: false
      }
      await notificationManager.publish(request)
    } catch (err) {
      console.error(`Failed to publish timer notification: ${JSON.stringify(err)}`)
    }
  }

  /** 摸鱼超过 15 分钟时的“老板靠近”提醒通知 */
  static async publishBossAlert(minutes: number): Promise<void> {
    try {
      const request: notificationManager.NotificationRequest = {
        id: BOSS_ALERT_NOTIFICATION_ID,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: '⚠️ 检测到老板靠近',
            text: `已摸鱼 ${minutes} 分钟，快切屏！`,
            additionalText: '摸鱼养韭菜'
          }
        },
        notificationSlotType: notificationManager.SlotType.SERVICE_INFORMATION,
        isOngoing: false,
        isUnremovable: false,
        tapDismissed: true
      }
      await notificationManager.publish(request)
    } catch (err) {
      console.error(`Failed to publish boss alert: ${JSON.stringify(err)}`)
    }
  }

  static async cancelTimer(): Promise<void> {
    try {
      await notificationManager.cancel(TIMER_NOTIFICATION_ID)
    } catch (err) {
      console.error(`Failed to cancel timer notification: ${JSON.stringify(err)}`)
    }
  }
}
