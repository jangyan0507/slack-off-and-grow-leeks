import { geoLocationManager } from '@kit.LocationKit'
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit'
import { NationalRankingService } from '../model/NationalRanking'

const PERMISSION_APPROX: Permissions = 'ohos.permission.APPROXIMATELY_LOCATION'

interface ProvinceCenter {
  name: string
  lat: number
  lon: number
}

const PROVINCE_CENTERS: ProvinceCenter[] = [
  { name: '北京市', lat: 39.90, lon: 116.40 }, { name: '天津市', lat: 39.13, lon: 117.20 },
  { name: '河北省', lat: 38.04, lon: 114.51 }, { name: '山西省', lat: 37.87, lon: 112.55 },
  { name: '内蒙古自治区', lat: 40.84, lon: 111.75 }, { name: '辽宁省', lat: 41.80, lon: 123.43 },
  { name: '吉林省', lat: 43.89, lon: 125.32 }, { name: '黑龙江省', lat: 45.80, lon: 126.53 },
  { name: '上海市', lat: 31.23, lon: 121.47 }, { name: '江苏省', lat: 32.06, lon: 118.80 },
  { name: '浙江省', lat: 30.27, lon: 120.15 }, { name: '安徽省', lat: 31.86, lon: 117.28 },
  { name: '福建省', lat: 26.08, lon: 119.30 }, { name: '江西省', lat: 28.68, lon: 115.86 },
  { name: '山东省', lat: 36.65, lon: 117.00 }, { name: '河南省', lat: 34.76, lon: 113.65 },
  { name: '湖北省', lat: 30.59, lon: 114.30 }, { name: '湖南省', lat: 28.23, lon: 112.94 },
  { name: '广东省', lat: 23.13, lon: 113.26 }, { name: '广西壮族自治区', lat: 22.82, lon: 108.32 },
  { name: '海南省', lat: 20.04, lon: 110.35 }, { name: '重庆市', lat: 29.56, lon: 106.55 },
  { name: '四川省', lat: 30.57, lon: 104.07 }, { name: '贵州省', lat: 26.65, lon: 106.63 },
  { name: '云南省', lat: 25.04, lon: 102.71 }, { name: '西藏自治区', lat: 29.65, lon: 91.12 },
  { name: '陕西省', lat: 34.34, lon: 108.94 }, { name: '甘肃省', lat: 36.06, lon: 103.83 },
  { name: '青海省', lat: 36.62, lon: 101.78 }, { name: '宁夏回族自治区', lat: 38.47, lon: 106.26 },
  { name: '新疆维吾尔自治区', lat: 43.83, lon: 87.62 }, { name: '香港特别行政区', lat: 22.32, lon: 114.17 },
  { name: '澳门特别行政区', lat: 22.20, lon: 113.54 }, { name: '台湾省', lat: 25.03, lon: 121.56 }
]

export class LocationService {
  /**
   * 获取当前所在省份。
   * 用户拒绝授权、关闭定位或定位失败时返回 null，由调用方使用默认省份。
   */
  static async locateProvince(context: common.UIAbilityContext): Promise<string | null> {
    try {
      const granted: boolean = await LocationService.requestPermission(context)
      if (!granted) {
        return null
      }
      if (!geoLocationManager.isLocationEnabled()) {
        return null
      }
      const location: geoLocationManager.Location = await geoLocationManager.getCurrentLocation({
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        timeoutMs: 10000
      })
      const byGeocoder: string | null = await LocationService.reverseGeocode(location.latitude, location.longitude)
      if (byGeocoder !== null) {
        return byGeocoder
      }
      return LocationService.nearestProvince(location.latitude, location.longitude)
    } catch (err) {
      console.error(`Failed to locate province: ${JSON.stringify(err)}`)
      return null
    }
  }

  private static async requestPermission(context: common.UIAbilityContext): Promise<boolean> {
    const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager()
    const result = await atManager.requestPermissionsFromUser(context, [PERMISSION_APPROX])
    return result.authResults.length > 0 && result.authResults[0] === 0
  }

  private static async reverseGeocode(lat: number, lon: number): Promise<string | null> {
    try {
      if (!geoLocationManager.isGeocoderAvailable()) {
        return null
      }
      const list: Array<geoLocationManager.GeoAddress> = await geoLocationManager.getAddressesFromLocation({
        latitude: lat,
        longitude: lon,
        maxItems: 1,
        locale: 'zh'
      })
      if (list.length === 0) {
        return null
      }
      const area: string = list[0].administrativeArea ?? ''
      return LocationService.matchProvince(area)
    } catch (err) {
      return null
    }
  }

  /** 行政区名和省份列表按前两个字匹配，例如"广东"/"广东省"都能匹配 */
  private static matchProvince(area: string): string | null {
    if (area.length < 2) {
      return null
    }
    const key: string = area.substring(0, 2)
    const names: string[] = NationalRankingService.getProvinceNames()
    for (let i = 0; i < names.length; i++) {
      if (names[i].substring(0, 2) === key) {
        return names[i]
      }
    }
    return null
  }

  private static nearestProvince(lat: number, lon: number): string {
    let best: string = NationalRankingService.DEFAULT_PROVINCE
    let bestDistance: number = Number.MAX_VALUE
    for (let i = 0; i < PROVINCE_CENTERS.length; i++) {
      const c: ProvinceCenter = PROVINCE_CENTERS[i]
      const dLat: number = c.lat - lat
      const dLon: number = (c.lon - lon) * Math.cos(lat * Math.PI / 180)
      const distance: number = dLat * dLat + dLon * dLon
      if (distance < bestDistance) {
        bestDistance = distance
        best = c.name
      }
    }
    return best
  }
}
