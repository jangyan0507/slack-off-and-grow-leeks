import { LeekStageImage } from '../model/LeekStageImage'

@ComponentV2
export struct LeekDisplay {
  @Require @Param leekIcon: string
  @Require @Param leekName: string
  @Require @Param leekExp: number
  @Require @Param nextLevelExp: number
  @Require @Param progressPercentage: number
  @Param stage: number = 0

  build() {
    Column({ space: 16 }) {
      // 显示阶段图片（如果有）
      if (this.stage >= 0 && this.stage <= 4) {
        Image(LeekStageImage.getImageUrl(this.stage))
          .width(140)
          .height(140)
          .objectFit(ImageFit.Contain)
          .margin({ bottom: 10 })
      } else {
        // 备用emoji显示
        Text(this.leekIcon)
          .fontSize(110)
          .textAlign(TextAlign.Center)
          .width('100%')
      }

      Text(this.leekName)
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_green'))
        .textAlign(TextAlign.Center)
        .width('100%')

      Column({ space: 8 }) {
        Row() {
          Text(this.leekName === '韭皇' ? `经验 ${this.leekExp} · 已满级` : `经验 ${this.leekExp} / ${this.nextLevelExp}`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))

          Blank()

          Text(`${this.progressPercentage}%`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_green'))
        }
        .width('100%')

        Progress({ value: this.progressPercentage, total: 100 })
          .color('#4CAF50')
          .backgroundColor($r('app.color.progress_bg'))
          .width('100%')
          .height(10)
          .borderRadius(5)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_bg'))
    .borderRadius(16)
    .shadow({ radius: 12, color: $r('app.color.shadow_color'), offsetY: 4 })
  }
}
