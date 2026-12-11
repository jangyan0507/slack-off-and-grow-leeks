import { ChartPoint, DailyStat, UserData } from '../model/UserData'
import { DateUtil } from '../utils/DateUtil'

/**
 * 摸鱼统计：把按天记录的分钟数聚合成日 / 周 / 月的折线图数据。
 */
export class StatsService {
  /** 记录某天新增的摸鱼分钟数 */
  static recordMinutes(data: UserData, date: string, minutes: number): void {
    if (minutes <= 0) {
      return
    }
    let existing: DailyStat | undefined = undefined
    for (let i = 0; i < data.dailyStats.length; i++) {
      if (data.dailyStats[i].date === date) {
        existing = data.dailyStats[i]
        break
      }
    }
    if (existing !== undefined) {
      existing.minutes += minutes
    } else {
      data.dailyStats.push({ date: date, minutes: minutes })
    }
    StatsService.prune(data)
  }

  /** 最近 days 天，每天一个点 */
  static buildDaily(data: UserData, days: number): ChartPoint[] {
    const result: ChartPoint[] = []
    const today: Date = new Date()
    for (let i = days - 1; i >= 0; i--) {
      const date: Date = StatsService.addDays(today, -i)
      const key: string = DateUtil.format(date)
      const point: ChartPoint = {
        label: `${date.getMonth() + 1}/${date.getDate()}`,
        value: StatsService.minutesOn(data, key)
      }
      result.push(point)
    }
    return result
  }

  /** 最近 weeks 周，每周（周一到周日）一个点 */
  static buildWeekly(data: UserData, weeks: number): ChartPoint[] {
    const result: ChartPoint[] = []
    const monday: Date = StatsService.weekStart(new Date())
    for (let i = weeks - 1; i >= 0; i--) {
      const start: Date = StatsService.addDays(monday, -7 * i)
      const end: Date = StatsService.addDays(start, 7)
      const point: ChartPoint = {
        label: `${start.getMonth() + 1}/${start.getDate()}`,
        value: StatsService.sumRange(data, DateUtil.format(start), DateUtil.format(end))
      }
      result.push(point)
    }
    return result
  }

  /** 最近 months 个月，每月一个点 */
  static buildMonthly(data: UserData, months: number): ChartPoint[] {
    const result: ChartPoint[] = []
    const today: Date = new Date()
    for (let i = months - 1; i >= 0; i--) {
      const start: Date = new Date(today.getFullYear(), today.getMonth() - i, 1)
      const end: Date = new Date(start.getFullYear(), start.getMonth() + 1, 1)
      const point: ChartPoint = {
        label: `${start.getMonth() + 1}月`,
        value: StatsService.sumRange(data, DateUtil.format(start), DateUtil.format(end))
      }
      result.push(point)
    }
    return result
  }

  /** 一组点的总和 */
  static total(points: ChartPoint[]): number {
    let sum: number = 0
    for (let i = 0; i < points.length; i++) {
      sum += points[i].value
    }
    return sum
  }

  private static minutesOn(data: UserData, date: string): number {
    for (let i = 0; i < data.dailyStats.length; i++) {
      if (data.dailyStats[i].date === date) {
        return data.dailyStats[i].minutes
      }
    }
    return 0
  }

  private static sumRange(data: UserData, start: string, endExclusive: string): number {
    let sum: number = 0
    for (let i = 0; i < data.dailyStats.length; i++) {
      const date: string = data.dailyStats[i].date
      if (date >= start && date < endExclusive) {
        sum += data.dailyStats[i].minutes
      }
    }
    return sum
  }

  private static addDays(base: Date, delta: number): Date {
    const date: Date = new Date(base.getFullYear(), base.getMonth(), base.getDate())
    date.setDate(date.getDate() + delta)
    return date
  }

  private static weekStart(date: Date): Date {
    const day: Date = new Date(date.getFullYear(), date.getMonth(), date.getDate())
    const weekday: number = day.getDay() // 0=周日 ... 6=周六
    const sinceMonday: number = (weekday + 6) % 7
    day.setDate(day.getDate() - sinceMonday)
    return day
  }

  private static prune(data: UserData): void {
    const maxRecords: number = 800
    if (data.dailyStats.length <= maxRecords) {
      return
    }
    data.dailyStats.sort((a: DailyStat, b: DailyStat): number => {
      if (a.date < b.date) {
        return -1
      }
      if (a.date > b.date) {
        return 1
      }
      return 0
    })
    data.dailyStats = data.dailyStats.slice(data.dailyStats.length - maxRecords)
  }
}
