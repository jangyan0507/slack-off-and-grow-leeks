/**
 * 全国排行（纯本地虚拟数据，无需服务器）
 * - 全国名次：根据一个固定的虚拟用户分布推算，同样的摸鱼时长名次永远一致
 * - 省市排行：各省份每日人均摸鱼分钟为固定虚拟数据
 */

export const RANKING_KEY_NAME: string = 'ranking_name'

export interface ProvinceRankItem {
  rank: number
  name: string
  avgMinutes: number
  isMine: boolean
}

interface ProvinceBase {
  name: string
  avgMinutes: number
}

const TOTAL_USERS: number = 1000000

interface RankAnchor {
  minutes: number
  rank: number
}

/** 今日摸鱼分钟 -> 全国名次，锚点之间线性插值 */
const RANK_ANCHORS: RankAnchor[] = [
  { minutes: 0, rank: 1000000 },
  { minutes: 45, rank: 800000 },
  { minutes: 75, rank: 500000 },
  { minutes: 120, rank: 150000 },
  { minutes: 180, rank: 100000 },
  { minutes: 240, rank: 50000 },
  { minutes: 360, rank: 10000 },
  { minutes: 480, rank: 1000 },
  { minutes: 720, rank: 1 }
]
/** 省市排行的"今天"从几点开始累积、几点结束（分钟数，从 0:00 起算） */
const DAY_START_MINUTE: number = 8 * 60
const DAY_END_MINUTE: number = 19 * 60
/** 这些地区没有用户，摸鱼时间固定为 0，且并列时排在最后 */
const ZERO_REGIONS: string[] = ['香港特别行政区', '澳门特别行政区', '台湾省']
/** 单个省份每天人均摸鱼分钟数上限 */
const DAILY_LIMIT: number = 170

const PROVINCE_BASE: ProvinceBase[] = [
  { name: '北京市', avgMinutes: 79 }, { name: '上海市', avgMinutes: 76 },
  { name: '广东省', avgMinutes: 74 }, { name: '浙江省', avgMinutes: 68 },
  { name: '江苏省', avgMinutes: 67 }, { name: '山东省', avgMinutes: 64 },
  { name: '河南省', avgMinutes: 62 }, { name: '四川省', avgMinutes: 61 },
  { name: '湖北省', avgMinutes: 59 }, { name: '福建省', avgMinutes: 58 },
  { name: '湖南省', avgMinutes: 56 }, { name: '安徽省', avgMinutes: 55 },
  { name: '重庆市', avgMinutes: 54 }, { name: '陕西省', avgMinutes: 53 },
  { name: '河北省', avgMinutes: 52 }, { name: '辽宁省', avgMinutes: 50 },
  { name: '云南省', avgMinutes: 49 }, { name: '黑龙江省', avgMinutes: 48 },
  { name: '广西壮族自治区', avgMinutes: 46 }, { name: '江西省', avgMinutes: 45 },
  { name: '山西省', avgMinutes: 44 }, { name: '贵州省', avgMinutes: 42 },
  { name: '吉林省', avgMinutes: 41 }, { name: '天津市', avgMinutes: 39 },
  { name: '海南省', avgMinutes: 38 }, { name: '内蒙古自治区', avgMinutes: 37 },
  { name: '新疆维吾尔自治区', avgMinutes: 35 }, { name: '甘肃省', avgMinutes: 34 },
  { name: '青海省', avgMinutes: 33 }, { name: '宁夏回族自治区', avgMinutes: 31 },
  { name: '西藏自治区', avgMinutes: 30 }, { name: '香港特别行政区', avgMinutes: 90 },
  { name: '澳门特别行政区', avgMinutes: 81 }, { name: '台湾省', avgMinutes: 72 }
]

const NICK_PREFIX: string[] = ['摸鱼', '快乐', '佛系', '划水', '躺平', '悠闲', '淡定', '带薪']
const NICK_SUFFIX: string[] = ['韭菜', '小能手', '达人', '老油条', '打工人', '鱼干', '咸鱼', '锦鲤']

function hashString(text: string): number {
  let h: number = 0
  for (let i = 0; i < text.length; i++) {
    h = Math.imul(h ^ text.charCodeAt(i), 16777619)
  }
  return h
}

function seededRandom(seed: number): number {
  const s: number = (Math.imul(seed, 1664525) + 1013904223) | 0
  return (s >>> 0) / 4294967296
}

export class NationalRankingService {
  static readonly DEFAULT_PROVINCE: string = '北京市'

  static getProvinceNames(): string[] {
    return PROVINCE_BASE.map((p: ProvinceBase): string => p.name)
  }

  static randomNickname(): string {
    const prefix: string = NICK_PREFIX[Math.floor(Math.random() * NICK_PREFIX.length)]
    const suffix: string = NICK_SUFFIX[Math.floor(Math.random() * NICK_SUFFIX.length)]
    const num: number = Math.floor(Math.random() * 900) + 100
    return `${prefix}${suffix}${num}`
  }

  /**
   * 各省市排行（按今天截至目前的人均摸鱼分钟降序）
   * - 数值随当天时间只增不减，8:00 前为 0，19:00 达到当天目标
   * - 当天目标由日期决定，第二天会重新生成
   */
  static getProvinceRanking(myProvince: string, now: number): ProvinceRankItem[] {
    const date: Date = new Date(now)
    const dayKey: string = `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`
    const minuteOfDay: number = date.getHours() * 60 + date.getMinutes() + date.getSeconds() / 60
    const progress: number = Math.min(1, Math.max(0, (minuteOfDay - DAY_START_MINUTE) / (DAY_END_MINUTE - DAY_START_MINUTE)))

    const list: ProvinceRankItem[] = PROVINCE_BASE.map((p: ProvinceBase): ProvinceRankItem => {
      if (ZERO_REGIONS.indexOf(p.name) >= 0) {
        return { rank: 0, name: p.name, avgMinutes: 0, isMine: p.name === myProvince }
      }
      const seed: number = hashString(`${dayKey}_${p.name}`)
      const target: number = Math.min(DAILY_LIMIT, Math.round(p.avgMinutes * (0.85 + seededRandom(seed) * 0.3)))
      const pace: number = 1 + seededRandom(seed + 1) * 0.2
      const value: number = Math.floor(target * Math.pow(progress, pace))
      return { rank: 0, name: p.name, avgMinutes: value, isMine: p.name === myProvince }
    })
    list.sort((a: ProvinceRankItem, b: ProvinceRankItem): number => {
      if (b.avgMinutes !== a.avgMinutes) {
        return b.avgMinutes - a.avgMinutes
      }
      const aZero: number = ZERO_REGIONS.indexOf(a.name) >= 0 ? 1 : 0
      const bZero: number = ZERO_REGIONS.indexOf(b.name) >= 0 ? 1 : 0
      return aZero - bZero
    })
    for (let i = 0; i < list.length; i++) {
      list[i].rank = i + 1
    }
    return list
  }

  /** 我的全国名次：按今日摸鱼分钟在锚点之间线性插值，penalty 为停止摸鱼造成的名次下滑 */
  static getNationalRank(minutes: number, penalty: number): number {
    const m: number = Math.max(0, minutes)
    let base: number = RANK_ANCHORS[RANK_ANCHORS.length - 1].rank
    for (let i = 1; i < RANK_ANCHORS.length; i++) {
      const prev: RankAnchor = RANK_ANCHORS[i - 1]
      const next: RankAnchor = RANK_ANCHORS[i]
      if (m <= next.minutes) {
        const t: number = (m - prev.minutes) / (next.minutes - prev.minutes)
        base = prev.rank + (next.rank - prev.rank) * t
        break
      }
    }
    const rank: number = Math.floor(base) + Math.floor(penalty)
    return Math.min(TOTAL_USERS, Math.max(1, rank))
  }
}
