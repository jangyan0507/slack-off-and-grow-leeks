/**
 * 广告位配置（只需要改这个文件）
 *
 * 1. 总开关：ADS_ENABLED 设为 false，所有广告位都不显示，也不占位置。
 * 2. 每个广告位（slot）对应页面上的一个位置，目前有：
 *    - AdSlot.SHOP_TOP     商店页顶部（金币下方）
 *    - AdSlot.SHOP_BOTTOM  商店页底部
 * 3. 要投放广告，就在 AD_LIST 里加一条：slot 选位置，enabled 控制单条开关。
 *    - imageUrl 留空则只显示文字卡片；填网络图片需要在 module.json5 申请 ohos.permission.INTERNET
 *    - linkUrl 留空则点击无反应；填写后点击会用系统浏览器打开
 * 4. 同一个 slot 配了多条时，取第一条 enabled 为 true 的。
 * 5. 以后接入广告 SDK 时，把 AdBanner.ets 里标注 TODO 的地方换成 SDK 的广告组件即可。
 */

export const ADS_ENABLED: boolean = true

export class AdSlot {
  static readonly SHOP_TOP: string = 'shop_top'
  static readonly SHOP_BOTTOM: string = 'shop_bottom'
}

export interface AdItem {
  slot: string
  enabled: boolean
  title: string
  desc: string
  imageUrl: string
  linkUrl: string
}

export const AD_LIST: AdItem[] = [
  {
    slot: AdSlot.SHOP_BOTTOM,
    enabled: false,
    title: '广告位招租',
    desc: '这里可以放你的广告，在 AdConfig.ets 里配置',
    imageUrl: '',
    linkUrl: ''
  }
]

export class AdConfig {
  static getAd(slot: string): AdItem | undefined {
    if (!ADS_ENABLED) {
      return undefined
    }
    for (let i = 0; i < AD_LIST.length; i++) {
      const item: AdItem = AD_LIST[i]
      if (item.slot === slot && item.enabled) {
        return item
      }
    }
    return undefined
  }
}
