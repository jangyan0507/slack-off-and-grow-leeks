# 《摸鱼养韭菜》项目结构

## 一、项目简介

《摸鱼养韭菜》是一款 HarmonyOS NEXT 原生应用（ArkTS + ArkUI），帮助打工人在摸鱼过程中养成虚拟韭菜，享受成长的快乐。

**副标题**：认真上班只能赚钱，认真摸鱼才能成为韭皇。😆

## 二、核心功能

- ✅ 韭菜成长系统：种子 → 幼苗 → 成熟韭菜 → 黄金韭菜 → 韭皇
- ✅ 摸鱼计时器：开始 / 暂停 / 继续 / 结束，基于时间戳计算，退出应用不丢时长
- ✅ 经验与金币系统：1 分钟摸鱼 = 1 经验 + 1 金币
- ✅ 成就系统：初级摸鱼人、摸鱼达人、老油条、韭菜王、韭皇降世
- ✅ 土地购买系统：5 块土地依次解锁
- ✅ 装饰系统：办公桌 +5%、咖啡机 +10%、摸鱼神器 +20%（相加叠加）
- ✅ 每日签到系统：连续签到奖励递增，断签自动重置
- ✅ 桌面服务卡片：展示阶段、进度、今日/累计时长与金币
- ✅ 摸鱼常驻通知：锁屏/通知栏显示“正在摸鱼 · 已持续 N 分钟”
- ✅ 两小时提醒：通过 ReminderAgent 定时提醒回来摸鱼
- ✅ 随机趣味文案、操作 Toast 提示
- ✅ 所有数据保存在本地 Preferences，无网络请求

## 三、目录结构

```
AppScope/
└── resources/base/element/string.json          # 应用名称（摸鱼养韭菜）

entry/src/main/
├── ets/
│   ├── model/
│   │   ├── UserData.ets                        # 数据接口、阶段/土地/装饰/成就配置
│   │   └── UserViewModel.ets                   # @ObservedV2 视图模型，核心业务编排
│   ├── service/
│   │   ├── TimerService.ets                    # 1 秒 UI 刷新定时器
│   │   ├── AchievementService.ets              # 成就检查与进度
│   │   ├── SignInService.ets                   # 每日签到
│   │   ├── FormService.ets                     # 服务卡片数据构建与刷新
│   │   ├── NotificationService.ets             # 计时常驻通知
│   │   └── ReminderService.ets                 # 每 2 小时摸鱼提醒
│   ├── storage/
│   │   └── StorageService.ets                  # Preferences 本地存储与数据归一化
│   ├── utils/
│   │   └── DateUtil.ets                        # 日期工具
│   ├── pages/
│   │   └── Index.ets                           # 首页 / 成就 / 商店 三个标签页
│   ├── components/
│   │   ├── LeekDisplay.ets                     # 韭菜展示与成长进度
│   │   ├── TimerDisplay.ets                    # 计时器与控制按钮
│   │   └── StatsCard.ets                       # 金币/今日/累计统计与签到
│   ├── widgets/pages/
│   │   └── LeekCard.ets                        # 桌面服务卡片 UI
│   ├── entryformability/
│   │   └── LeekFormAbility.ets                 # 服务卡片 FormExtensionAbility
│   ├── entryability/
│   │   └── EntryAbility.ets                    # 应用入口，注入 UIAbilityContext
│   └── entrybackupability/
│       └── EntryBackupAbility.ets              # 备份扩展
└── resources/base/profile/
    ├── form_config.json                        # 服务卡片配置
    └── main_pages.json                         # 页面路由
```

## 四、核心类说明

### UserData（model/UserData.ets）

- `UserData` 接口：完整本地存档结构（分钟、金币、经验、签到、会话时间戳等）
- `LeekStage`：5 个成长阶段、阶段经验阈值、进度百分比
- `Land`：土地价格与解锁数量
- `DecorationCatalog`：装饰品定义与加成累加
- `AchievementCatalog`：成就定义（时长 / 阶段两类指标）

### UserViewModel（model/UserViewModel.ets）

- 使用 ArkUI 状态管理 V2：`@ObservedV2` + `@Trace`
- 统一持有存档对象 `UserData`，UI 只读取 `@Trace` 字段
- 计时采用 `sessionStartAt` / `sessionElapsedMs` / `sessionCommittedMinutes`，每秒只结算“新增的整分钟”
- 负责开始/暂停/继续/结束、签到、购买、成就检查、阶段升级、服务卡片与通知刷新

### TimerService（service/TimerService.ets）

- 仅负责每 1 秒触发一次 UI 刷新，真正的结算由 ViewModel 按时间戳完成

### StorageService（storage/StorageService.ets）

- 使用 `@kit.ArkData` 的 `preferences`
- 读取时逐字段归一化，兼容旧版本残缺存档
- 首次启动 `lastSignInDate` 为空，保证新用户当天即可签到

### AchievementService / SignInService

- 成就解锁会直接发放金币，并返回本次解锁名称用于 Toast
- 签到按连续天数发奖：第 1 天 50、第 2 天 100、第 3~6 天 200、第 7 天 500，之后循环

### FormService / LeekFormAbility / LeekCard

- `FormService` 构建卡片数据并推送到所有已添加的卡片实例
- `LeekFormAbility` 在卡片创建/定时更新时读取 Preferences 并刷新
- `LeekCard` 使用 `@Entry(storage)` + `@LocalStorageProp` 渲染

### NotificationService / ReminderService

- `NotificationService`：开始摸鱼时创建常驻通知，暂停时更新为“已暂停”，结束时取消
- `ReminderService`：通过 `reminderAgentManager` 排定倒计时提醒，每 2 小时一次，点击提醒回到应用

## 五、成长体系

| 阶段 | 名称 | 图标 | 经验要求 |
|------|------|------|----------|
| 0 | 种子 | 🌱 | 0 |
| 1 | 幼苗 | 🌿 | 100 |
| 2 | 成熟韭菜 | ☘️ | 500 |
| 3 | 黄金韭菜 | ✨ | 2000 |
| 4 | 韭皇 | 👑 | 10000 |

## 六、经济系统

### 金币获取

- 摸鱼 1 分钟 = 1 金币
- 签到、成就奖励额外发放金币

### 土地升级

| 土地 | 价格 |
|------|------|
| 第 1 块 | 免费 |
| 第 2 块 | 500 金币 |
| 第 3 块 | 2000 金币 |
| 第 4 块 | 5000 金币 |
| 第 5 块 | 10000 金币 |

### 装饰品

| 装饰品 | 价格 | 速度加成 |
|--------|------|----------|
| 办公桌 | 200 金币 | +5% |
| 咖啡机 | 1000 金币 | +10% |
| 摸鱼神器 | 5000 金币 | +20% |

加成采用相加叠加：三件全买为 `1 + 0.05 + 0.10 + 0.20 = 1.35` 倍经验速度。金币始终为 1 分钟 1 枚，不受加成影响。

## 七、成就系统

| 成就 | 条件 | 奖励 |
|------|------|------|
| 初级摸鱼人 | 累计 1 小时 | 100 金币 |
| 摸鱼达人 | 累计 10 小时 | 500 金币 |
| 老油条 | 累计 100 小时 | 1000 金币 |
| 韭菜王 | 解锁黄金韭菜 | 2000 金币 |
| 韭皇降世 | 解锁韭皇 | 10000 金币 |

## 八、签到系统

| 连续天数 | 奖励 |
|----------|------|
| 第 1 天 | 50 金币 |
| 第 2 天 | 100 金币 |
| 第 3~6 天 | 200 金币 |
| 第 7 天 | 500 金币 |
| 第 8 天起 | 重新从第 1 天开始 |

断签（昨天未签到）会重置为第 1 天。

## 九、技术栈

- HarmonyOS NEXT / ArkTS / ArkUI
- 状态管理 V2：`@ObservedV2`、`@Trace`、`@ComponentV2`、`@Local`、`@Param`、`@Event`
- 存储：Preferences（本地键值对）
- 卡片：FormKit + FormExtensionAbility
- 通知：NotificationKit + ReminderAgent
- 架构：MVVM

## 十、构建和运行

### 前置条件

- DevEco Studio（含 HarmonyOS NEXT SDK 6.1.1 / API 24）
- 真机或模拟器

### 命令行构建

```powershell
$env:DEVECO_SDK_HOME="C:\Program Files\Huawei\DevEco Studio\sdk"
$env:NODE_HOME="C:\Program Files\Huawei\DevEco Studio\tools\node"
& "C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" `
  --mode module -p product=default assembleHap --no-daemon
```

产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`

未配置签名时会输出 unsigned HAP，真机安装需在 `build-profile.json5` 中配置 `signingConfigs`。

### 在 IDE 中运行

1. DevEco Studio 打开项目并 Sync
2. 连接设备或启动模拟器
3. Run（Shift+F10）

## 十一、关键实现细节

### 数据流

```
UI 操作 → UserViewModel → Service → UserData → StorageService → Preferences
                              ↓
                      @Trace 字段驱动 UI 刷新
```

### 计时与结算

- 开始：记录 `sessionStartAt = Date.now()`
- 每秒：`elapsed = sessionElapsedMs + (now - sessionStartAt)`
- 只结算 `floor(elapsed / 60000)` 比已结算分钟多出来的部分，避免重复加分
- 暂停：把当前片段写入 `sessionElapsedMs`，清零 `sessionStartAt`，状态落盘
- 结束：结算剩余分钟，清空会话字段并取消常驻通知
- 应用重启：若 `timerRunning` 为真，按时间戳补齐离线期间产生的分钟数

### 装饰品加成

- 加成相加：`totalBonus = 0.05 + 0.10 + 0.20`
- 经验按 `minutes * (1 + totalBonus)` 计算
- 不足 1 点的部分存入 `expBonusCarry`，下次结算继续累计，避免长时间误差

### 服务卡片

- 卡片数据：阶段名称/图标、经验进度、今日分钟、累计小时、金币、运行状态
- 计时中每 5 分钟主动刷新一次，卡片自身也配置了定时更新
- 未添加卡片时刷新逻辑会安全跳过

### 通知与提醒

- 计时常驻通知使用 `SERVICE_INFORMATION` 通道
- 提醒使用 `PUBLISH_AGENT_REMINDER`（normal 级、安装即授权）
- 一次排定 6 个每 2 小时的倒计时提醒，应用再次启动时自动补排

## 十二、已知限制

MVP 版本暂不支持：

- ❌ 云端同步 / 社交 / 排行榜 / AI
- ⚠️ 系统级“实况窗”（Live View）需要申请系统白名单与专属权限，本项目改用常驻通知提供等价的锁屏计时展示
- ⚠️ 服务卡片需要用户手动添加到桌面后才会显示

## 十三、调试建议

- 修改 `StorageService.createDefaultUserData()` 可快速构造测试初始状态
- Preferences 文件位置：`/data/app/el2/base/com.you.fishleek/preferences/fishleek_data`
- 计时器在 `aboutToDisappear` 与 ViewModel `destroy()` 中都会清理，避免泄漏
