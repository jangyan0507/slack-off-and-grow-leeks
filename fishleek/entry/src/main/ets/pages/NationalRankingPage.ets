import { NationalRankingService, ProvinceRankItem } from '../model/NationalRanking'

@ComponentV2
export struct NationalRankingPage {
  @Param nickname: string = ''
  @Param province: string = NationalRankingService.DEFAULT_PROVINCE
  @Param todayMinutes: number = 0
  @Param rankPenalty: number = 0
  @Param locationOk: boolean = false
  @Param nowTick: number = 0
  @Event onEditNickname: () => void = () => {}
  @Event onRelocate: () => void = () => {}
  @Event onOpenPrivacy: () => void = () => {}

  getRankIcon(rank: number): string {
    if (rank === 1) {
      return '🥇'
    }
    if (rank === 2) {
      return '🥈'
    }
    if (rank === 3) {
      return '🥉'
    }
    return `${rank}`
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('🏆 排行榜')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_green'))
          .width('100%')

        this.myCard()
        this.provinceBoard()

        Text('隐私政策')
          .fontSize(13)
          .fontColor($r('app.color.text_green'))
          .width('100%')
          .height(40)
          .textAlign(TextAlign.Center)
          .padding({ top: 4, bottom: 8 })
          .onClick(() => {
            this.onOpenPrivacy()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  myCard() {
    Column({ space: 10 }) {
      Row() {
        Text(this.nickname)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('修改昵称')
          .fontSize(12)
          .fontColor($r('app.color.text_green'))
          .height(40)
          .padding({ left: 8, right: 8 })
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.onEditNickname()
          })
      }
      .width('100%')

      Row({ space: 8 }) {
        Text('全国排名')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
        Text(`第 ${NationalRankingService.getNationalRank(this.todayMinutes, this.rankPenalty)} 名`)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_orange'))
      }
      .width('100%')

      Row({ space: 8 }) {
        Text(this.locationOk ? `📍 当前定位：${this.province}` : `📍 未获取到定位，默认：${this.province}`)
          .fontSize(13)
          .fontColor(this.locationOk ? $r('app.color.text_green') : $r('app.color.text_secondary'))
          .layoutWeight(1)
        Text('重新定位')
          .fontSize(12)
          .fontColor($r('app.color.text_green'))
          .height(40)
          .padding({ left: 8, right: 8 })
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.onRelocate()
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_bg'))
    .borderRadius(16)
  }

  @Builder
  provinceBoard() {
    Column({ space: 8 }) {
      Text('📍 各省市排行（日均摸鱼分钟）')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      ForEach(NationalRankingService.getProvinceRanking(this.province, this.nowTick), (item: ProvinceRankItem) => {
        Row({ space: 10 }) {
          Text(this.getRankIcon(item.rank))
            .fontSize(item.rank <= 3 ? 20 : 14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_secondary'))
            .width(36)
            .textAlign(TextAlign.Center)

          Text(item.name)
            .fontSize(15)
            .fontWeight(item.isMine ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(item.isMine ? $r('app.color.text_orange') : $r('app.color.text_primary'))
            .layoutWeight(1)

          if (item.isMine) {
            Text('我的省份')
              .fontSize(11)
              .fontColor($r('app.color.text_on_color'))
              .backgroundColor($r('app.color.btn_orange_bg'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
          }

          Text(`${item.avgMinutes} 分钟/天`)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .padding(10)
        .backgroundColor(item.isMine ? $r('app.color.row_bg_mine') : $r('app.color.row_bg'))
        .borderRadius(10)
      }, (item: ProvinceRankItem) => `${item.name}_${item.rank}_${item.avgMinutes}_${item.isMine}`)
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_bg'))
    .borderRadius(16)
  }
}
