# HealthZhangshijieDallo（脉迹 / PulseTrail）

以摄像头 PPG 测量为核心的原生 iOS 健康应用，按《需求文档.md》与《架构方案.md》（方案 M：函数式核心 + 命令式外壳）实现。

## 环境

- Xcode 16.0+（本项目在 Xcode 27.1 验证）
- iOS 16.0+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.46+

## 构建

```bash
xcodegen generate
xcodebuild -project HealthZhangshijieDallo.xcodeproj \
  -scheme HealthZhangshijieDallo \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.0' \
  -derivedDataPath ./DerivedData build
```

## 测试

```bash
# 单元测试（内容、分档、成就、额度、评分、加密、存储）
xcodebuild -project HealthZhangshijieDallo.xcodeproj -scheme HealthZhangshijieDallo \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.0' \
  -derivedDataPath ./DerivedData test -only-testing:HealthZhangshijieDalloTests

# UI 测试（真实入口、返回、核心流程与截图证据）
xcodebuild -project HealthZhangshijieDallo.xcodeproj -scheme HealthZhangshijieDallo \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.0' \
  -derivedDataPath ./DerivedData test -only-testing:HealthZhangshijieDalloUITests
```

模拟器没有摄像头。UI 测试通过 `-HZSimulateCamera` 使用合成 PPG 信号验证采集之后的完整链路；真机相机路径仍实现于 `Sources/Presentation/Measure/PPGCaptureHZService.swift`，需在真机上完成联调。

## 配置

- Bundle ID、显示名、订阅商品 ID 来自 `项目信息.json` 与 `project.yml`。
- 订阅商品需要在上架前于 App Store Connect 配置真实商品与价格。
- 付费墙、资讯、配方图片与远程内容更新需要项目方提供对应服务地址后才能接入。当前缺失条件和已完成的本地替代见 `功能调整清单.md`。
- HealthKit 需要真实签名能力；模拟器上可验证授权流程，但不能验证真实健康数据读写。

## 验证证据

- `Verification/logs/`：Debug/Release 构建、单元测试、UI 测试真实日志。
- `Verification/screenshots/`：UI 测试导出的页面截图（01–33）以及浅色/深色主界面（34–35）。
- `Verification/acceptance-evidence.json`：需求、状态与证据路径的机器可读索引。
- `Verification/app-extension-validation.json`、`Verification/device-support-*.txt`：扩展白名单与设备族校验。

## 文档

- `需求文档.md`：原始需求（未修改）。
- `架构方案.md`：固定架构方案（未修改）。
- `功能调整清单.md`：实现调整、依授权移除项与核查证据。
- `阶段四校验报告.md`：最终实现范围、验证结果与待配置事项。
