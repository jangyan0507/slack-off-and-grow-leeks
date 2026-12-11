let storage: LocalStorage = new LocalStorage()

@Entry(storage)
@Component
struct LeekCard {
  @LocalStorageProp('stageName') stageName: string = '种子'
  @LocalStorageProp('stageIcon') stageIcon: string = '🌱'
  @LocalStorageProp('todayMinutes') todayMinutes: number = 0
  @LocalStorageProp('totalHours') totalHours: number = 0
  @LocalStorageProp('coins') coins: number = 0
  @LocalStorageProp('progress') progress: number = 0
  @LocalStorageProp('isRunning') isRunning: boolean = false
  @LocalStorageProp('runningMinutes') runningMinutes: number = 0
  @LocalStorageProp('updateTime') updateTime: string = '--:--'

  build() {
    Column({ space: 8 }) {
      Row({ space: 6 }) {
        Text(this.stageIcon)
          .fontSize(28)

        Column({ space: 2 }) {
          Text(this.stageName)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2E7D32')

          Text(this.isRunning ? `正在摸鱼 ${this.runningMinutes} 分钟` : '摸鱼养韭菜')
            .fontSize(10)
            .fontColor(this.isRunning ? '#D32F2F' : '#666666')
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text(`💰${this.coins}`)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#C43E00')
      }
      .width('100%')

      Progress({ value: this.progress, total: 100 })
        .color('#4CAF50')
        .backgroundColor('#E0E0E0')
        .width('100%')
        .height(6)
        .borderRadius(3)

      Row() {
        Text(`今日 ${this.todayMinutes} 分钟`)
          .fontSize(11)
          .fontColor('#666')

        Blank()

        Text(`累计 ${this.totalHours} 小时`)
          .fontSize(11)
          .fontColor('#666')
      }
      .width('100%')

      Text(`更新于 ${this.updateTime}`)
        .fontSize(9)
        .fontColor('#757575')
        .width('100%')
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .height('100%')
    .padding(14)
    .backgroundColor('#F6F8F4')
    .borderRadius(16)
  }
}
