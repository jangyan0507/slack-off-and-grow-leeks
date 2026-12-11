interface Particle {
  dx: number
  dy: number
  emoji: string
  size: number
}

const EMOJIS: string[] = ['💥', '🔥', '✨', '🎉', '🌟', '🥬', '💰']
const PARTICLE_COUNT: number = 40
const DURATION_MS: number = 1800

/** 全屏爆炸特效，播放完成后触发 onFinish，不拦截触摸 */
@ComponentV2
export struct ExplosionEffect {
  @Event onFinish: () => void = () => {}
  @Local progress: number = 0
  private particles: Particle[] = []
  private timerId: number = -1

  aboutToAppear(): void {
    for (let i = 0; i < PARTICLE_COUNT; i++) {
      const angle: number = (Math.PI * 2 * i) / PARTICLE_COUNT + Math.random() * 0.3
      const distance: number = 120 + Math.random() * 240
      this.particles.push({
        dx: Math.cos(angle) * distance,
        dy: Math.sin(angle) * distance,
        emoji: EMOJIS[i % EMOJIS.length],
        size: 20 + Math.random() * 20
      })
    }
    const startAt: number = Date.now()
    this.timerId = setInterval(() => {
      const t: number = Math.min(1, (Date.now() - startAt) / DURATION_MS)
      this.progress = 1 - (1 - t) * (1 - t)
      if (t >= 1) {
        this.stop()
        this.onFinish()
      }
    }, 30)
  }

  aboutToDisappear(): void {
    this.stop()
  }

  private stop(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#FF9800')
        .opacity(0.35 * (1 - this.progress))

      Text('💥')
        .fontSize(120)
        .opacity(1 - this.progress * 0.7)
        .scale({ x: 0.3 + this.progress * 2.2, y: 0.3 + this.progress * 2.2 })

      ForEach(this.particles, (p: Particle) => {
        Text(p.emoji)
          .fontSize(p.size)
          .translate({ x: p.dx * this.progress, y: p.dy * this.progress })
          .opacity(1 - this.progress * this.progress)
          .rotate({ angle: this.progress * 360 })
      })
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
  }
}
