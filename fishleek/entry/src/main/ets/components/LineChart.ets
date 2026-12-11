import { ChartPoint } from '../model/UserData'

/**
 * 简单的折线统计图：用 Canvas 绘制网格线、折线和数据点，底部用 Text 显示横轴标签。
 */
@ComponentV2
export struct LineChart {
  @Require @Param points: ChartPoint[]
  @Param lineColor: string = '#4CAF50'
  @Param unit: string = '分钟'

  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  build() {
    Column({ space: 8 }) {
      Row() {
        Text(`最高 ${this.maxValue()} ${this.unit}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Blank()

        Text(`合计 ${this.totalValue()} ${this.unit}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      Canvas(this.context)
        .width('100%')
        .height(160)
        .onReady(() => {
          this.draw()
        })

      Row() {
        ForEach(this.points, (point: ChartPoint, index: number) => {
          Text(point.label)
            .fontSize(9)
            .fontColor($r('app.color.text_secondary'))
        }, (point: ChartPoint, index: number) => `${point.label}_${index}`)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(14)
    .backgroundColor($r('app.color.card_bg'))
    .borderRadius(16)
    .shadow({ radius: 12, color: $r('app.color.shadow_color'), offsetY: 4 })
  }

  @Monitor('points')
  onPointsChanged(): void {
    if (this.context.width > 0) {
      this.draw()
    }
  }

  private maxValue(): number {
    let max: number = 0
    for (let i = 0; i < this.points.length; i++) {
      if (this.points[i].value > max) {
        max = this.points[i].value
      }
    }
    return max
  }

  private totalValue(): number {
    let sum: number = 0
    for (let i = 0; i < this.points.length; i++) {
      sum += this.points[i].value
    }
    return sum
  }

  private draw(): void {
    const width: number = this.context.width
    const height: number = this.context.height
    if (width <= 0 || height <= 0) {
      return
    }
    this.context.clearRect(0, 0, width, height)

    const left: number = 6
    const right: number = width - 6
    const top: number = 10
    const bottom: number = height - 10
    const plotWidth: number = right - left
    const plotHeight: number = bottom - top

    let max: number = 1
    for (let i = 0; i < this.points.length; i++) {
      if (this.points[i].value > max) {
        max = this.points[i].value
      }
    }

    // 横向网格线
    this.context.strokeStyle = 'rgba(128,128,128,0.35)'
    this.context.lineWidth = 1
    for (let i = 0; i <= 3; i++) {
      const y: number = top + plotHeight * i / 3
      this.context.beginPath()
      this.context.moveTo(left, y)
      this.context.lineTo(right, y)
      this.context.stroke()
    }

    const count: number = this.points.length
    if (count === 0) {
      return
    }
    if (count === 1) {
      const x: number = (left + right) / 2
      const y: number = bottom - plotHeight * (this.points[0].value / max)
      this.context.beginPath()
      this.context.fillStyle = this.lineColor
      this.context.arc(x, y, 4, 0, Math.PI * 2)
      this.context.fill()
      return
    }

    // 折线
    this.context.beginPath()
    this.context.strokeStyle = this.lineColor
    this.context.lineWidth = 2
    for (let i = 0; i < count; i++) {
      const x: number = left + plotWidth * i / (count - 1)
      const y: number = bottom - plotHeight * (this.points[i].value / max)
      if (i === 0) {
        this.context.moveTo(x, y)
      } else {
        this.context.lineTo(x, y)
      }
    }
    this.context.stroke()

    // 数据点
    this.context.fillStyle = this.lineColor
    for (let i = 0; i < count; i++) {
      const x: number = left + plotWidth * i / (count - 1)
      const y: number = bottom - plotHeight * (this.points[i].value / max)
      this.context.beginPath()
      this.context.arc(x, y, 3, 0, Math.PI * 2)
      this.context.fill()
    }
  }
}
