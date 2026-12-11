 import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'
import { resourceManager } from '@kit.LocalizationKit'
import { StorageService } from '../storage/StorageService'

const DOMAIN: number = 0x0000
const TAG: string = 'FishLeek'
const BAR_BG_LIGHT: string = '#F6F8F4'
const BAR_BG_DARK: string = '#121212'
const BAR_CONTENT_LIGHT: string = '#000000'
const BAR_CONTENT_DARK: string = '#FFFFFF'

export default class EntryAbility extends UIAbility {
  private mainWin: window.Window | undefined = undefined

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
      AppStorage.setOrCreate('abilityContext', this.context)
      StorageService.getInstance().init(this.context)
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to init ability. Cause: %{public}s', JSON.stringify(err))
    }
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate')
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load content. Cause: %{public}s', JSON.stringify(err))
        return
      }
      hilog.info(DOMAIN, TAG, '%{public}s', 'Succeeded in loading the content.')
      try {
        const win: window.Window = windowStage.getMainWindowSync()
        this.mainWin = win
        this.applySystemBarStyle(win)
      } catch (error) {
        hilog.error(DOMAIN, TAG, 'Failed to apply system bar style. Cause: %{public}s', JSON.stringify(error))
      }
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onForeground')
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onBackground')
  }

  onConfigurationUpdate(newConfig: Configuration): void {
    if (this.mainWin === undefined) {
      return
    }
    try {
      this.applySystemBarStyle(this.mainWin)
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Failed to refresh system bar style. Cause: %{public}s', JSON.stringify(error))
    }
  }

  /** 状态栏、底部导航条跟随深浅色，与页面底色融合，避免遮挡和色差 */
  private applySystemBarStyle(win: window.Window): void {
    const isDark: boolean =
      this.context.resourceManager.getConfigurationSync().colorMode === resourceManager.ColorMode.DARK
    const barBg: string = isDark ? BAR_BG_DARK : BAR_BG_LIGHT
    const barContent: string = isDark ? BAR_CONTENT_DARK : BAR_CONTENT_LIGHT
    win.setWindowSystemBarProperties({
      statusBarColor: barBg,
      statusBarContentColor: barContent,
      navigationBarColor: barBg,
      navigationBarContentColor: barContent
    })
  }
}
