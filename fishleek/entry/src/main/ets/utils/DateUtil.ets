export class DateUtil {
  static pad(value: number): string {
    return value < 10 ? `0${value}` : `${value}`
  }

  static format(date: Date): string {
    return `${date.getFullYear()}-${DateUtil.pad(date.getMonth() + 1)}-${DateUtil.pad(date.getDate())}`
  }

  static todayString(): string {
    return DateUtil.format(new Date())
  }

  static yesterdayString(): string {
    const date: Date = new Date()
    date.setDate(date.getDate() - 1)
    return `${date.getFullYear()}-${DateUtil.pad(date.getMonth() + 1)}-${DateUtil.pad(date.getDate())}`
  }
}
