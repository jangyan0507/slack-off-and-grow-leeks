@ComponentV2
export struct StatsCard {
  @Require @Param coins: number
  @Require @Param todayMinutes: number
  @Require @Param totalText: string
  @Require @Param signedToday: boolean
  @Require @Param signInDays: number
  @Event onSignIn: () => void = () => {
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        this.statItem('💰', '金币', `${this.coins}`)
        this.statItem('📅', '今日', `${this.todayMinutes}分钟`)
        this.statItem('⏱️', '累计', this.totalText)
      }
      .width('100%')

      Button(this.signedToday ? `今日已签到 · 连续 ${this.signInDays} 天` : '签到领取金币')
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .backgroundColor(this.signedToday ? $r('app.color.btn_disabled_bg') : $r('app.color.btn_orange_bg'))
        .fontColor(this.signedToday ? $r('app.color.btn_disabled_text') : $r('app.color.text_on_color'))
        .borderRadius(21)
        .enabled(!this.signedToday)
        .onClick(() => this.onSignIn())
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.coin_card_bg'))
    .borderRadius(16)
    .shadow({ radius: 12, color: $r('app.color.shadow_color'), offsetY: 4 })
  }

  @Builder
  statItem(icon: string, label: string, value: string) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(26)

      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))

      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }
}
