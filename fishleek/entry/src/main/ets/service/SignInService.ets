import { SignInResult, UserData } from '../model/UserData'
import { DateUtil } from '../utils/DateUtil'

export class SignInService {
  static getSignInReward(day: number): number {
    if (day === 1) {
      return 50
    }
    if (day === 2) {
      return 100
    }
    if (day === 3) {
      return 200
    }
    if (day === 7) {
      return 500
    }
    if (day >= 4 && day <= 6) {
      return 200
    }
    return 50
  }

  static isSignedToday(userData: UserData): boolean {
    return userData.lastSignInDate === DateUtil.todayString()
  }

  static checkDailySignIn(userData: UserData): SignInResult {
    const today: string = DateUtil.todayString()
    if (userData.lastSignInDate === today) {
      return { success: false, reward: 0, message: '今天已经签到过了，明天再来吧' }
    }

    let newSignInDays: number = 1
    if (userData.lastSignInDate === DateUtil.yesterdayString()) {
      newSignInDays = userData.signInDays + 1
    }
    if (newSignInDays > 7) {
      newSignInDays = 1
    }

    const reward: number = SignInService.getSignInReward(newSignInDays)
    userData.coins += reward
    userData.lastSignInDate = today
    userData.signInDays = newSignInDays

    return {
      success: true,
      reward: reward,
      message: `签到成功，连续第 ${newSignInDays} 天，获得 ${reward} 金币`
    }
  }
}
