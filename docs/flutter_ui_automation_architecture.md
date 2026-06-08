# Flutter UI Automation Architecture

本项目使用三层 UI 自动化。

## Layer 1: Flutter Web + CDP

`scripts/ui_flow_audit_cdp.mjs` 在 `flutter build web` 后启动本地 HTTP 服务和 headless Chrome，通过 CDP 控制 Flutter Web。主点击优先使用 `Semantics.identifier` 生成的 `flt-semantics-identifier`，训练格子这类动态内容使用 Accessibility Tree 坐标点击。输出：

- `build/ui-automation/web-cdp/result.json`
- `build/ui-automation/web-cdp/screenshots/*.png`
- 兼容旧路径：`screenshots/ui_flow_audit_web/*.png`

## Layer 2: Flutter Key Finder

Widget 测试使用 `ValueKey<String>`，关键入口定义在 `lib/testing/app_test_keys.dart`。`scripts/run_ui_automation_layers.sh` 使用 `flutter test --machine` 输出机器日志，再由 `scripts/generate_allure_results.mjs` 转成 Allure case result。

如果设置 `DEVICE_ID`，脚本会尝试运行 `integration_test/app_flow_test.dart`；未设置时 native integration 在 Allure 中标记为 skipped。

## Layer 3: Screenshot UI Acceptance

`scripts/visual_snapshot_gate.mjs` 读取 Layer 1 的截图，验证 PNG 可读、尺寸符合移动视口、截图不是空白。每张截图都有独立 checks 并进入 Allure。

## Reporting

`npm run ui:layers` 是总入口。输出：

- `build/ui-automation/allure-results`
- `build/ui-automation/allure-report`
- `build/ui-automation/summary.json`

报告里包含命令日志、Web/CDP 嵌套步骤、Flutter test case、截图验收和 native integration skip reason。
