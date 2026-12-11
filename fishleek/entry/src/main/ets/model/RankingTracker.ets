import { StorageService } from '../storage/StorageService'

const KEY_PENALTY: string = 'ranking_penalty'
const KEY_CHECKPOINT: string = 'ranking_checkpoint'
const KEY_RUNNING: string = 'ranking_running'

/** 停止摸鱼后，每分钟下滑的名次 */
const DECAY_PER_IDLE_MINUTE: number = 100
/** 摸鱼中，每分钟额外追回的名次 */
const RECOVER_PER_RUN_MINUTE: number = 300
const MAX_PENALTY: number = 500000

/**
 * 名次惩罚值：停止摸鱼后随时间累积，摸鱼时逐步追回。
 * 按状态切换点结算并持久化，重启应用后也能继续计算。
 */
export class RankingTracker {
  private static penalty: number = 0
  private static checkpoint: number = 0
  private static running: boolean = false

  static async init(timerRunning: boolean): Promise<void> {
    const storage: StorageService = StorageService.getInstance()
    const savedPenalty: number = Number(await storage.getText(KEY_PENALTY))
    const savedCheckpoint: number = Number(await storage.getText(KEY_CHECKPOINT))
    const savedRunning: string = await storage.getText(KEY_RUNNING)
    RankingTracker.penalty = Number.isFinite(savedPenalty) ? savedPenalty : 0
    RankingTracker.checkpoint = Number.isFinite(savedCheckpoint) && savedCheckpoint > 0 ? savedCheckpoint : Date.now()
    RankingTracker.running = savedRunning === '1'
    await RankingTracker.setRunning(timerRunning)
  }

  static async setRunning(running: boolean): Promise<void> {
    RankingTracker.settle(Date.now())
    RankingTracker.running = running
    await RankingTracker.persist()
  }

  /** 当前名次惩罚值（含尚未结算的这一段时间） */
  static getPenalty(): number {
    return RankingTracker.compute(Date.now())
  }

  private static compute(now: number): number {
    const minutes: number = Math.max(0, (now - RankingTracker.checkpoint) / 60000)
    let value: number = RankingTracker.penalty
    if (RankingTracker.running) {
      value -= minutes * RECOVER_PER_RUN_MINUTE
    } else {
      value += minutes * DECAY_PER_IDLE_MINUTE
    }
    return Math.min(MAX_PENALTY, Math.max(0, value))
  }

  private static settle(now: number): void {
    RankingTracker.penalty = RankingTracker.compute(now)
    RankingTracker.checkpoint = now
  }

  private static async persist(): Promise<void> {
    const storage: StorageService = StorageService.getInstance()
    await storage.putText(KEY_PENALTY, `${RankingTracker.penalty}`)
    await storage.putText(KEY_CHECKPOINT, `${RankingTracker.checkpoint}`)
    await storage.putText(KEY_RUNNING, RankingTracker.running ? '1' : '0')
  }
}
