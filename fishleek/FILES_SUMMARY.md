# 《摸鱼养韭菜》完整文件清单

## 📋 项目文件总览

```
fishleek/
├── 📄 README.md                    ← 项目介绍和使用指南
├── 📄 QUICK_START.md               ← 5分钟快速开始
├── 📄 PROJECT_STRUCTURE.md         ← 项目架构详解
├── 📄 DEVELOPMENT_GUIDE.md         ← 开发指南
├── 📄 FILES_SUMMARY.md             ← 本文件
│
└── entry/src/main/ets/
    ├── 📁 model/                   ← 数据模型层 (2个文件)
    │   ├── UserData.ets            (380行)
    │   │   ├── UserData 接口：用户全量数据
    │   │   ├── LeekStage 类：5阶段管理
    │   │   ├── Achievement 类：4个成就
    │   │   ├── Land 类：土地价格表
    │   │   └── Decoration 类：装饰品系统
    │   │
    │   └── UserViewModel.ets       (180行)
    │       ├── MVVM视图模型
    │       ├── 状态管理（@Trace @State）
    │       └── 操作方法（startTimer、stopTimer等）
    │
    ├── 📁 service/                 ← 业务逻辑层 (3个文件)
    │   ├── TimerService.ets        (160行)
    │   │   ├── 计时器逻辑
    │   │   ├── 每秒更新回调
    │   │   └── 装饰品加成计算
    │   │
    │   ├── AchievementService.ets  (80行)
    │   │   ├── 成就检测
    │   │   ├── 自动解锁
    │   │   └── 奖励计算
    │   │
    │   └── SignInService.ets       (60行)
    │       ├── 每日签到逻辑
    │       ├── 连续天数计数
    │       └── 奖励发放
    │
    ├── 📁 storage/                 ← 数据存储层 (1个文件)
    │   └── StorageService.ets      (120行)
    │       ├── Preferences初始化
    │       ├── 数据序列化/反序列化
    │       └── 本地持久化
    │
    ├── 📁 components/              ← UI组件层 (4个文件)
    │   ├── LeekDisplay.ets         (70行)
    │   │   ├── 韭菜图标展示
    │   │   ├── 经验进度条
    │   │   └── 等级名称
    │   │
    │   ├── TimerDisplay.ets        (70行)
    │   │   ├── 大字体计时显示
    │   │   ├── 开始/暂停/结束按钮
    │   │   └── 状态管理
    │   │
    │   ├── StatsCard.ets           (90行)
    │   │   ├── 统计信息卡片
    │   │   ├── 金币/今日/累计显示
    │   │   └── 签到按钮
    │   │
    │   └── TabContent.ets          (30行)
    │       └── 标签页容器
    │
    ├── 📁 pages/                   ← 页面层 (1个文件)
    │   └── Index.ets               (450行)
    │       ├── 主应用入口
    │       ├── Tab1: 首页
    │       │   ├── 韭菜展示区
    │       │   ├── 计时器区
    │       │   ├── 统计卡片
    │       │   └── 签到功能
    │       ├── Tab2: 成就页
    │       │   ├── 成就列表
    │       │   ├── 进度条
    │       │   └── 奖励显示
    │       └── Tab3: 商店页
    │           ├── 土地购买
    │           └── 装饰品购买
    │
    └── 📁 entryability/            ← 应用入口 (1个文件)
        └── EntryAbility.ets        (60行)
            ├── 应用生命周期
            ├── 存储初始化
            └── 主页面加载
```

## 📊 代码统计

| 类别 | 文件数 | 代码行数 | 说明 |
|------|--------|---------|------|
| Model | 2 | 560 | 数据模型 + ViewModel |
| Service | 3 | 300 | 业务逻辑 |
| Storage | 1 | 120 | 数据存储 |
| Components | 4 | 260 | UI组件 |
| Pages | 1 | 450 | 主页面 |
| Ability | 1 | 60 | 应用入口 |
| **总计** | **13** | **~1,750** | **完整应用** |

## 🔑 核心功能分布

### 计时功能
📌 **位置**: `TimerService.ets`
- setInterval每秒更新
- pause/resume支持
- 经验和金币累计
- 装饰品加成应用

### 数据存储
📌 **位置**: `StorageService.ets`
- Preferences初始化
- JSON序列化
- 自动保存/恢复

### 成就系统
📌 **位置**: `AchievementService.ets`
- 4个成就定义
- 实时检测条件
- 自动解锁和奖励

### 签到系统
📌 **位置**: `SignInService.ets`
- 连续天数跟踪
- 阶梯式奖励
- 断连重置

### UI更新
📌 **位置**: `Index.ets` + `components/`
- 3个标签页
- 4个独立组件
- 状态自动绑定

## 🎯 快速查找

### 我想修改...

| 需求 | 文件 | 位置 |
|------|------|------|
| 韭菜阶段 | UserData.ets | LeekStage类 |
| 经验计算 | TimerService.ets | startTimer方法 |
| 金币系统 | TimerService.ets | 分钟数计算 |
| 装饰品 | UserData.ets | Decoration类 |
| 土地价格 | UserData.ets | Land类 |
| 成就条件 | AchievementService.ets | checkAndUnlock方法 |
| 签到奖励 | SignInService.ets | getSignInReward方法 |
| 首页UI | Index.ets | buildHomePage方法 |
| 成就页UI | Index.ets | buildAchievementsPage方法 |
| 商店页UI | Index.ets | buildShopPage方法 |

## 🚀 编译流程

```
源代码 (*.ets)
    ↓ [编译]
ArkTS编译器
    ↓ [链接]
HAP包 (.hap)
    ↓ [部署]
设备/模拟器
    ↓ [运行]
应用启动
```

## 💾 数据流向

```
UI操作
    ↓
ViewModel.method()
    ↓
Service.operation()
    ↓
ViewModel.state = ...
    ↓
Storage.save()
    ↓
Preferences存储
```

## 🧪 测试覆盖

### 单元测试场景
- ✅ 计时器加减
- ✅ 经验升级判定
- ✅ 成就解锁
- ✅ 签到逻辑
- ✅ 购买验证
- ✅ 装饰品加成

### 集成测试
- ✅ 整个摸鱼流程
- ✅ 数据持久化
- ✅ 应用重启恢复
- ✅ 多标签页切换

## 📦 依赖关系

```
Index (主页)
├── LeekDisplay (组件)
├── TimerDisplay (组件)
├── StatsCard (组件)
└── UserViewModel (数据)
    ├── TimerService (定时)
    ├── AchievementService (成就)
    ├── SignInService (签到)
    ├── UserData (模型)
    └── StorageService (存储)
```

## 🎓 学习路径

**初级开发者**:
1. 读 QUICK_START.md
2. 理解 UserData.ets
3. 研究 Index.ets

**中级开发者**:
1. 读 PROJECT_STRUCTURE.md
2. 研究 TimerService.ets
3. 理解 MVVM架构

**高级开发者**:
1. 读 DEVELOPMENT_GUIDE.md
2. 优化性能
3. 扩展功能

## 🔗 文件间调用关系

```
EntryAbility
    ↓
  Index (Page)
    ↓ (创建)
  UserViewModel
    ├─→ TimerService
    ├─→ AchievementService
    ├─→ SignInService
    └─→ StorageService
        └─→ UserData
```

## 📝 注释规范

- 文件注释: 文件顶部
- 类注释: 类定义前
- 方法注释: 方法定义前 (仅复杂逻辑)
- 属性注释: 属性定义旁

## 🎨 代码风格

- **命名**: camelCase (方法、变量) / PascalCase (类、接口)
- **缩进**: 2个空格
- **长度**: 单行<120字符
- **导入**: 按路径深度排序

## 🔒 安全考虑

- ✅ 本地数据，无网络传输
- ✅ Preferences自动加密
- ✅ 无敏感信息存储
- ✅ 数据隔离（应用私有目录）

## ⚡ 性能优化建议

- [ ] 大列表虚拟化
- [ ] 计时器防抖
- [ ] 批量UI更新
- [ ] 大数字格式化缓存

---

**最后编辑**: 2026-12-10
**版本**: 1.0.0 (MVP)
**状态**: ✅ 完成可运行

