/**
 * 韭菜养成记 - 华为手表表盘
 * 根据步数养成韭菜，步数不足会被"割"
 */

import preferences from '@ohos.data.preferences';
import sensor from '@ohos.sensor';
import batteryInfo from '@ohos.batteryInfo';

enum GrowthStage {
  SEED = 0,
  SPROUT = 1,
  MATURE = 2,
  GOLDEN = 3,
  PERFECT = 4
}

const STAGE_CONFIG = [
  { name: '种子', image: '$media:leek_seed', steps: 0, color: '#8B4513' },
  { name: '幼苗', image: '$media:leek_sprout', steps: 1000, color: '#90EE90' },
  { name: '成熟', image: '$media:leek_mature', steps: 3000, color: '#32CD32' },
  { name: '黄金体', image: '$media:leek_golden', steps: 5000, color: '#FFD700' },
  { name: '完美形态', image: '$media:leek_perfect', steps: 10000, color: '#FF69B4' }
];

const STORAGE_KEY = 'leek_watchface';

@Entry
@Component
struct WatchFace {
  @State currentSteps: number = 0;
  @State currentStage: GrowthStage = GrowthStage.SEED;
  @State currentTime: string = '';
  @State currentDate: string = '';
  @State batteryLevel: number = 100;

  private dataStore: preferences.Preferences | null = null;
  private lastRecordedDate: string = '';

  async aboutToAppear() {
    await this.initDataStore();
    await this.loadLastDayData();
    this.startTimeUpdate();
    this.startStepCounter();
    this.startBatteryUpdate();
  }

  async initDataStore() {
    try {
      this.dataStore = await preferences.getPreferences(getContext(this), STORAGE_KEY);
      const savedStage = await this.dataStore.get('currentStage', GrowthStage.SEED) as number;
      this.currentStage = savedStage;
    } catch (err) {
      console.error('数据存储初始化失败:', err);
    }
  }

  async loadLastDayData() {
    if (!this.dataStore) return;

    try {
      const today = this.getDateString();
      const lastDate = await this.dataStore.get('lastDate', '') as string;
      this.lastRecordedDate = lastDate;

      if (lastDate !== today && lastDate !== '') {
        await this.handleDayReset();
        await this.dataStore.put('lastDate', today);
        await this.dataStore.flush();
      } else if (lastDate === '') {
        await this.dataStore.put('lastDate', today);
        await this.dataStore.flush();
      }

      this.currentSteps = await this.dataStore.get('dailySteps', 0) as number;
    } catch (err) {
      console.error('加载数据失败:', err);
    }
  }

  private getDateString(): string {
    const now = new Date();
    return `${now.getFullYear()}-${now.getMonth() + 1}-${now.getDate()}`;
  }

  async handleDayReset() {
    if (!this.dataStore) return;

    try {
      const yesterdaySteps = await this.dataStore.get('dailySteps', 0) as number;
      const currentStage = await this.dataStore.get('currentStage', GrowthStage.SEED) as number;

      if (yesterdaySteps < STAGE_CONFIG[currentStage].steps) {
        this.currentStage = GrowthStage.SPROUT;
        await this.dataStore.put('currentStage', GrowthStage.SPROUT);
      }

      this.currentSteps = 0;
      await this.dataStore.put('dailySteps', 0);
    } catch (err) {
      console.error('日期重置失败:', err);
    }
  }

  getStageBySteps(steps: number): GrowthStage {
    if (steps >= 10000) return GrowthStage.PERFECT;
    if (steps >= 5000) return GrowthStage.GOLDEN;
    if (steps >= 3000) return GrowthStage.MATURE;
    if (steps >= 1000) return GrowthStage.SPROUT;
    return GrowthStage.SEED;
  }

  startStepCounter() {
    try {
      sensor.on(sensor.SensorId.PEDOMETER, (data) => {
        if (data && data.steps !== undefined) {
          this.currentSteps = data.steps;
          this.updateGrowthStageAndSave();
        }
      }, { interval: 1000000000 });
    } catch (err) {
      console.error('步数传感器初始化失败:', err);
      this.simulateStepsForTesting();
    }
  }

  private async updateGrowthStageAndSave() {
    const newStage = this.getStageBySteps(this.currentSteps);

    if (newStage !== this.currentStage) {
      this.currentStage = newStage;
    }

    if (this.dataStore) {
      try {
        await this.dataStore.put('currentStage', this.currentStage);
        await this.dataStore.put('dailySteps', this.currentSteps);
        await this.dataStore.flush();
      } catch (err) {
        console.error('保存数据失败:', err);
      }
    }
  }

  private simulateStepsForTesting() {
    setInterval(() => {
      if (this.currentSteps < 15000) {
        this.currentSteps += Math.floor(Math.random() * 100);
      }
      const newStage = this.getStageBySteps(this.currentSteps);
      if (newStage !== this.currentStage) {
        this.currentStage = newStage;
      }
    }, 1000);
  }

  startBatteryUpdate() {
    try {
      this.updateBatteryLevel();
      setInterval(() => {
        this.updateBatteryLevel();
      }, 60000);
    } catch (err) {
      console.error('电池信息获取失败:', err);
    }
  }

  updateBatteryLevel() {
    try {
      this.batteryLevel = batteryInfo.batterySOC;
    } catch (err) {
      this.batteryLevel = 85;
    }
  }

  startTimeUpdate() {
    this.updateTime();
    setInterval(() => {
      this.updateTime();
    }, 1000);
  }

  updateTime() {
    const now = new Date();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    this.currentTime = `${hours}:${minutes}`;

    const month = String(now.getMonth() + 1).padStart(2, '0');
    const day = String(now.getDate()).padStart(2, '0');
    const weekdays = ['日', '一', '二', '三', '四', '五', '六'];
    const weekday = weekdays[now.getDay()];
    this.currentDate = `${month}-${day} 周${weekday}`;
  }

  getLeekImagePath(): string {
    return STAGE_CONFIG[this.currentStage].image;
  }

  getProgressHint(): string {
    const nextStageIndex = Math.min(this.currentStage + 1, STAGE_CONFIG.length - 1);
    const nextStageSteps = STAGE_CONFIG[nextStageIndex].steps;
    const remaining = nextStageSteps - this.currentSteps;

    if (this.currentStage === GrowthStage.PERFECT) {
      return '✨ 完美形态！';
    }

    if (remaining > 0) {
      return `再走 ${remaining} 步升级`;
    }

    return '保持步数，继续成长！';
  }

  build() {
    Column() {
      Text(this.currentTime)
        .fontSize(60)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 20 })

      Text(this.currentDate)
        .fontSize(16)
        .fontColor('#CCCCCC')
        .textAlign(TextAlign.Center)
        .width('100%')

      Image(this.getLeekImagePath())
        .width(280)
        .height(220)
        .objectFit(ImageFit.Contain)
        .margin({ top: 15, bottom: 10 })

      Text(STAGE_CONFIG[this.currentStage].name)
        .fontSize(22)
        .fontColor(STAGE_CONFIG[this.currentStage].color)
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .width('100%')

      Text(`${this.currentSteps} 步`)
        .fontSize(24)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 5 })

      Text(this.getProgressHint())
        .fontSize(13)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 3 })

      Blank()

      Row() {
        Text(`🔋 ${this.batteryLevel}%`)
          .fontSize(14)
          .fontColor('#CCCCCC')
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 15 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
    .justifyContent(FlexAlign.SpaceAround)
    .alignItems(ItemAlign.Center)
  }
}
