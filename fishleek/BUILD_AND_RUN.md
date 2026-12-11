# 构建和运行指南 - 《摸鱼养韭菜》

## 🎯 一键构建

### 前置要求
```
✓ DevEco Studio 5.0+
✓ HarmonyOS NEXT SDK已配置
✓ 设备或模拟器已连接
✓ 开发者模式已启用
```

## 📱 构建步骤

### 方法1：DevEco Studio GUI（推荐新手）

#### 步骤1：打开项目
```
1. 启动DevEco Studio
2. File → Open
3. 选择fishleek文件夹
4. 等待项目加载（2-3分钟）
```

#### 步骤2：同步依赖
```
提示出现时 → 点击 "Sync Now"
或者：
Build → Sync Now → 等待完成
```

#### 步骤3：构建
```
Build → Build HAP
或快捷键：Ctrl + Shift + B

输出：
build/outputs/default/entry-default-signed.hap
```

#### 步骤4：运行
```
Run → Run 'entry'
或快捷键：Shift + F10

应用自动部署并启动！
```

### 方法2：命令行构建（高级用户）

#### 使用hvigorw脚本
```bash
cd fishleek

# 完整构建
./hvigorw assembleDebug

# 仅构建HAP
./hvigorw assembleHap

# 清理构建
./hvigorw clean
```

#### 编译输出位置
```
entry/build/outputs/default/entry-default-signed.hap
```

## 🚀 部署到设备

### 连接设备
```bash
# 查看已连接设备
hdc list targets

# 有线连接
hdc -t [serial_number] shell

# 无线连接（同一网络）
hdc connect ip:port
```

### 安装应用
```bash
# 自动安装（DevEco Studio）
Run → Run 'entry'

# 或手动安装
hdc install entry-default-signed.hap
```

### 启动应用
```bash
# 自动启动（DevEco Studio）
应用自动启动

# 或手动启动
hdc shell am start -n com.you.fishleek/com.you.fishleek.EntryAbility
```

## 🧪 验证安装

### 检查应用是否运行
```bash
# 查看日志
hdc shell hilog

# 查看进程
hdc shell ps | grep fishleek

# 查看数据文件
hdc file recv /data/app/el2/base/com.you.fishleek/ ./
```

## ⚙️ 常见问题排查

### Q1: 编译失败：SDK not found
**解决**:
```
1. File → Settings → Language & Frameworks → HarmonyOS SDK
2. 确保SDK路径正确
3. 点击 "Download" 下载最新SDK
4. 重启DevEco Studio
```

### Q2: 编译失败：Cannot resolve 'ArkData'
**解决**:
```
1. Build → Sync Now
2. 确保oh-package.json中包含依赖
3. 清理缓存：Build → Clean
4. 重新构建
```

### Q3: 部署失败：Device not found
**解决**:
```
1. 确保设备已连接：hdc list targets
2. 启用开发者模式和USB调试
3. 检查USB连接
4. 重启DevEco Studio和设备
```

### Q4: 应用启动崩溃
**解决**:
```
1. 查看日志：hdc hilog
2. 检查权限：设置 → 应用和权限
3. 卸载重装：hdc uninstall com.you.fishleek
4. 清理数据：rm -rf /data/app/el2/base/com.you.fishleek/
```

## 📊 构建配置文件

### build-profile.json5
```json5
{
  app: { signingConfigs: [...], products: [...] },
  modules: [
    {
      name: 'entry',
      srcPath: './entry',
      targets: ['default']
    }
  ]
}
```

### entry/build-profile.json5
```json5
{
  apiType: 'stageMode',
  buildOption: { targetApi: 12 }
}
```

## 🔍 调试技巧

### 1. 启用调试日志
在任何类中添加：
```typescript
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000
const TAG = 'FishLeek'

hilog.info(DOMAIN, TAG, 'Debug message: %{public}s', JSON.stringify(data))
```

### 2. 查看日志
```bash
# 实时日志
hdc shell hilog

# 过滤特定应用
hdc shell hilog -t FishLeek

# 保存日志到文件
hdc shell hilog > debug.log
```

### 3. 性能分析
DevEco Studio → Tools → Profiler
- 监控CPU使用率
- 监控内存使用
- 分析帧率

## 📦 HAP文件详解

### HAP包结构
```
entry-default-signed.hap (最终交付物)
├── .well-known/              (签名信息)
├── ets/                       (编译后的JS代码)
├── resources/                 (资源文件)
├── module.json                (模块配置)
└── ...
```

### 签名配置
```
signingConfigs: {
  default: {
    storeFile: '...',
    storePassword: '...',
    keyAlias: '...'
  }
}
```

## 🔄 增量构建

### 只编译改动部分
```bash
# 增量构建（快速）
./hvigorw assembleDebug

# 完整重新构建（慢但干净）
./hvigorw clean assembleDebug
```

## 📱 多设备测试

### 在多个设备上运行
```bash
# 查看所有设备
hdc list targets

# 指定设备构建
./hvigorw assembleDebug -a [device_id]

# 批量部署
for device in $(hdc list targets); do
  hdc -t $device install entry-default-signed.hap
done
```

## 🎯 性能优化

### 构建优化
```gradle
// 在build-profile.json5中
{
  "buildOption": {
    "incrementBuild": true,      // 启用增量构建
    "minifyDebug": false,         // 调试版本不混淆
    "minifyRelease": true         // 发布版本混淆
  }
}
```

### 运行时优化
- 使用LazyForEach替代ForEach大列表
- 避免在render中进行复杂计算
- 使用@Trace而非@State管理大对象

## 🚢 发布到应用市场

### 1. 生成发布版本
```
Build → Build Release HAP
```

### 2. 签名配置
```
使用发布私钥签名
确保包名：com.you.fishleek
```

### 3. 应用描述
```
应用名：摸鱼养韭菜
副标题：认真摸鱼才能成为韭皇
分类：游戏/娱乐
```

## 📋 检查清单

在提交前检查：

```
□ 编译无错误
□ 应用正常运行
□ 所有功能可用
□ 数据正确保存
□ UI布局合理
□ 性能良好（帧率>50fps）
□ 无内存泄漏
□ 错误日志清晰
□ 文档完整
□ 版本号更新
```

## 💡 最佳实践

### 1. 定期测试
```
每次修改后运行
Build & Run (Shift+F10)
检查日志和UI
```

### 2. 版本管理
```
alpha → beta → release
每个版本更新版本号
维护changelog
```

### 3. 代码审查
```
关键代码提交前审查
性能敏感代码基准测试
UI更改前截图对比
```

## 🆘 获取帮助

### 官方资源
- [HarmonyOS官网](https://www.harmonyos.com)
- [DevEco Studio文档](https://developer.huawei.com/consumer/cn/deveco-studio)
- [ArkTS官方文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-intro)

### 社区支持
- Stack Overflow (harmonyos tag)
- 华为开发者论坛
- GitHub Issues

### 调试资源
- Device File Explorer (查看文件)
- Profiler (性能分析)
- Logcat (日志查看)

---

**构建时间**: ~2-3分钟
**目标设备**: HarmonyOS NEXT 12+
**最小SDK**: API 12

🎉 **现在开始构建吧！**
