# 《摸鱼养韭菜》开发指南

## 项目完成情况

✅ **MVP 版本已全部完成**（7天开发目标）

### 已实现功能
- ✅ 韭菜5阶段成长系统
- ✅ 精确计时器（开始、暂停、继续、结束）
- ✅ 经验与金币系统（1分钟 = 1经验 + 1金币）
- ✅ 本地数据存储（Preferences）
- ✅ 成就系统（4个成就）
- ✅ 土地购买系统（5块地）
- ✅ 装饰品系统（3种装饰，提升5%-20%速度）
- ✅ 每日签到系统
- ✅ 完整MVVM架构
- ✅ 3页签标签页UI（首页、成就、商店）

### 未实现功能（后续版本）
- ❌ 云同步
- ❌ 社交功能
- ❌ 排行榜
- ❌ AI推荐

## 文件清单

### 核心模型层（model/）
```
model/
├── UserData.ets           (380行) - 数据模型和常量类
└── UserViewModel.ets      (180行) - 视图模型，处理UI交互
```

**核心接口**：
```typescript
interface UserData {
  totalMinutes: number       // 总摸鱼时间（分钟）
  todayMinutes: number       // 今日摸鱼时间
  coins: number              // 金币
  exp: number                // 经验值
  currentStage: number       // 当前阶段（0-4）
  lands: number              // 拥有的土地数
  achievements: string[]     // 已解锁成就
  decorations: string[]      // 已购买装饰品
  ...
}
```

### 业务逻辑层（service/）
```
service/
├── TimerService.ets        (160行) - 计时器逻辑，每秒更新
├── AchievementService.ets  (80行)  - 成就检测和解锁
└── SignInService.ets       (60行)  - 每日签到逻辑
```

### 数据存储层（storage/）
```
storage/
└── StorageService.ets      (120行) - Preferences本地存储
```

### UI组件层（components/）
```
components/
├── LeekDisplay.ets         (70行)  - 韭菜展示和进度条
├── TimerDisplay.ets        (70行)  - 计时器UI
├── StatsCard.ets           (90行)  - 统计信息卡片
└── TabContent.ets          (30行)  - 标签页容器
```

### 页面层（pages/）
```
pages/
└── Index.ets               (450行) - 主页面（3个标签页）
```

### 应用入口（entryability/）
```
entryability/
└── EntryAbility.ets        (60行)  - 应用生命周期管理
```

## 总代码统计

- **总文件数**: 13个.ets文件
- **总代码行数**: ~1,700行
- **架构**: MVVM + Service + Storage
- **UI框架**: ArkUI
- **数据存储**: HarmonyOS Preferences

## 核心设计原则

### 1. MVVM架构
```
View (UI) ↔ ViewModel ↔ Model (Data)
     ↓
  Service ↔ Storage
```

### 2. 数据流向
```
用户点击 → ViewModel.method() 
  → Service.operation() 
  → ViewModel.state更新 
  → UI自动刷新
```

### 3. 计时逻辑
```
setInterval(每1秒) {
  currentMinutes += 1/60
  exp += (Math.floor(分钟数) × 速度加成)
  coins = totalMinutes + currentMinutes
  triggerCallback()
}
```

### 4. 装饰品加成
```
总加成 = 1
for (each decoration) {
  总加成 × decoration.speedBoost
}
```

## 关键技术点

### 1. 计时器实现
- 使用`setInterval`每秒更新
- 销毁时必须`clearInterval`
- 支持pause/resume操作

### 2. 数据持久化
- 使用Preferences存储JSON字符串
- `init()`时初始化，`saveUserData()`时保存
- 自动处理序列化/反序列化

### 3. 成就系统
- 每次更新数据时检测成就条件
- 解锁时自动给予金币奖励
- 存储已解锁成就ID

### 4. UI状态管理
- @State修饰器声明响应式数据
- @Trace修饰器用于对象追踪
- 组件接收@Require参数

## 开发建议

### 添加新功能
1. 在UserData接口中添加字段
2. 在ViewModel中添加操作方法
3. 在Service中实现业务逻辑
4. 在页面中添加UI
5. 在StorageService中持久化

### 性能优化方向
- [ ] 虚拟列表优化成就和商店页
- [ ] 计时器防抖优化
- [ ] 大数字格式化显示

### 功能扩展方向
1. **云同步**：添加CloudService
2. **排行榜**：添加RankingService + API
3. **主题系统**：ThemeService + 多套UI
4. **动画系统**：AnimationService
5. **音效系统**：AudioService

## 调试方法

### 查看存储数据
```bash
# 在DevEco Studio中打开Device File Explorer
# 路径：/data/app/el2/base/com.you.fishleek/preferences/
```

### 快速测试数据
在StorageService.getDefaultUserData()修改初始值：
```typescript
exp: 9999,  // 快速测试韭皇
coins: 50000,
```

### 日志输出
```typescript
console.log('调试信息', value)
// 在DevEco Studio Logcat中查看
```

## 常见坑点

### 1. 计时器泄漏
❌ 错误：
```typescript
startTimer() {
  this.timerID = setInterval(() => {...}, 1000)
}
```
✅ 正确：销毁时必须clearInterval

### 2. 状态管理混乱
❌ 错误：直接修改引用对象
```typescript
this.userData.coins = 100  // 可能不会触发UI更新
```
✅ 正确：
```typescript
this.userData = { ...this.userData, coins: 100 }
```

### 3. 计算精度问题
❌ 错误：
```typescript
分钟数 = this.currentMinutes
```
✅ 正确：
```typescript
分钟数 = Math.floor(this.currentMinutes)
```

## 测试用例

### 功能测试

#### 计时器测试
- [ ] 点击开始，计时器运行
- [ ] 点击暂停，计时器停止
- [ ] 点击继续，计时器继续
- [ ] 点击结束，数据保存，界面重置

#### 经验和金币测试
- [ ] 摸鱼60分钟，获得60经验和60金币
- [ ] 经验达到100，升级到幼苗
- [ ] 经验达到500，升级到成熟
- [ ] 经验达到2000，升级到黄金，解锁成就

#### 装饰品测试
- [ ] 购买办公桌，速度+5%
- [ ] 购买咖啡机，速度+10%
- [ ] 多个装饰品效果叠加

#### 成就测试
- [ ] 1小时获得初级摸鱼人成就
- [ ] 100小时获得老油条成就
- [ ] 解锁黄金韭菜获得韭菜王成就
- [ ] 解锁韭皇获得韭皇降世成就

#### 签到测试
- [ ] 首次签到，显示Day 1，获得50金币
- [ ] 第二天签到，显示Day 2，获得100金币
- [ ] 间断签到，计数重置为1
- [ ] Day 7签到，获得500金币

#### 土地购买测试
- [ ] 第1块地免费，自动拥有
- [ ] 第2块地500金币，可购买
- [ ] 金币不足时，购买按钮禁用
- [ ] 已购买的地显示✅标记

### 边界测试
- [ ] 超大数字显示（99999小时+）
- [ ] 应用后台再前台，数据保留
- [ ] 重启应用，数据恢复

## 交付清单

- ✅ 完整的ArkTS源代码（1700+行）
- ✅ MVVM架构实现
- ✅ 本地数据存储
- ✅ 完整的功能实现
- ✅ 项目文档
- ✅ 开发指南
- ✅ 代码注释

## 后续改进计划

### Phase 2（服务器支持）
- 添加云同步服务
- 实现排行榜功能
- 多设备数据同步

### Phase 3（社交功能）
- 好友系统
- 分享成就
- 实时对战

### Phase 4（内容扩展）
- 更多主题和皮肤
- 动画和特效
- 音效系统

## 参考资源

- [HarmonyOS NEXT官方文档](https://developer.huawei.com/consumer/cn/harmonyos)
- [ArkTS语言官方文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-intro-0000001715346172)
- [ArkUI组件库](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkui-overview-0000001820999609)

---

**项目状态**: MVP版本完成，可直接运行
**最后更新**: 2026-12-10
**开发时间**: 7天（符合MVP计划）

祝你摸鱼愉快！成为韭皇指日可待！👑
