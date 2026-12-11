@ComponentV2
export struct TimerDisplay {
  @Require @Param minutes: number
  @Require @Param seconds: number
  @Require @Param isRunning: boolean
  @Require @Param sessionActive: boolean
  @Require @Param funText: string
  @Event onStart: () => void = () => {
  }
  @Event onPause: () => void = () => {
  }
  @Event onResume: () => void = () => {
  }
  @Event onStop: () => void = () => {
  }

  build() {
    Column({ space: 16 }) {
      Text(`${this.pad(this.minutes)}:${this.pad(this.seconds)}`)
        .fontSize(64)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_red'))
        .textAlign(TextAlign.Center)
        .width('100%')
        .fontFamily('monospace')

      Text(this.funText)
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
        .width('100%')

      if (!this.sessionActive) {
        Button('开始摸鱼')
          .width('100%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .backgroundColor($r('app.color.btn_green_bg'))
          .fontColor($r('app.color.text_on_color'))
          .borderRadius(25)
          .onClick(() => this.onStart())
      } else {
        Row({ space: 12 }) {
          if (this.isRunning) {
            Button('暂停')
              .layoutWeight(1)
              .height(50)
              .fontSize(16)
              .backgroundColor($r('app.color.amber_bg'))
              .fontColor($r('app.color.text_on_amber'))
              .borderRadius(25)
              .onClick(() => this.onPause())
          } else {
            Button('继续')
              .layoutWeight(1)
              .height(50)
              .fontSize(16)
              .backgroundColor($r('app.color.btn_green_bg'))
              .fontColor($r('app.color.text_on_color'))
              .borderRadius(25)
              .onClick(() => this.onResume())
          }

          Button('结束')
            .layoutWeight(1)
            .height(50)
            .fontSize(16)
            .backgroundColor($r('app.color.red_bg'))
            .fontColor($r('app.color.text_on_color'))
            .borderRadius(25)
            .onClick(() => this.onStop())
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_bg'))
    .borderRadius(16)
    .shadow({ radius: 12, color: $r('app.color.shadow_color'), offsetY: 4 })
  }

  private pad(value: number): string {
    return value < 10 ? `0${value}` : `${value}`
  }
}
