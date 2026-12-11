/**
 * 只负责驱动 1 秒一次的 UI 刷新。
 * 真正的计时与结算由 UserViewModel 基于时间戳完成，
 * 这样即使应用退到后台或被杀掉，时间也不会丢失。
 */
export class TimerService {
  private timerId: number = -1

  start(onTick: () => void): void {
    if (this.timerId !== -1) {
      return
    }
    this.timerId = setInterval(onTick, 1000)
  }

  stop(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  isRunning(): boolean {
    return this.timerId !== -1
  }
}
