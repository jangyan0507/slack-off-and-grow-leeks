import { common } from '@kit.AbilityKit'
import { AdConfig, AdItem } from '../model/AdConfig'

/**
 * 通用广告位组件：<AdBanner({ slot: AdSlot.SHOP_TOP }) />
 * 该位置没有启用的广告时，不渲染也不占空间。
 */
@ComponentV2
export struct AdBanner {
  @Param slot: string = ''
  @Local ad: AdItem | undefined = undefined

  aboutToAppear(): void {
    this.ad = AdConfig.getAd(this.slot)
  }

  async openAd(url: string): Promise<void> {
    if (url.length === 0) {
      return
    }
    try {
      const context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
      await context.startAbility({
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: url
      })
    } catch (err) {
      console.error(`Failed to open ad link: ${JSON.stringify(err)}`)
    }
  }

  build() {
    if (this.ad !== undefined) {
      // TODO: 接入广告 SDK 后，把下面这个 Row 换成 SDK 提供的广告组件
      Row({ space: 12 }) {
        if (this.ad.imageUrl.length > 0) {
          Image(this.ad.imageUrl)
            .width(64)
            .height(64)
            .borderRadius(10)
            .objectFit(ImageFit.Cover)
        }

        Column({ space: 4 }) {
          Text(this.ad.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.ad.desc)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text('广告')
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.tag_bg'))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
          .alignSelf(ItemAlign.Start)
      }
      .width('100%')
      .padding(14)
      .backgroundColor($r('app.color.card_bg'))
      .borderRadius(14)
      .onClick(() => {
        if (this.ad !== undefined) {
          this.openAd(this.ad.linkUrl)
        }
      })
    }
  }
}
