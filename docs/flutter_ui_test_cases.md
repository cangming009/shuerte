# Flutter UI Test Cases

## APP-L1-001 首页-测评-训练-结果-记录-我的主链路

- Layer: Web/CDP
- Evidence: `build/ui-automation/web-cdp/result.json`
- Screenshots: `build/ui-automation/web-cdp/screenshots/*.png`
- Steps: 首次启动、重开跳过启动页、首次测评、数字训练、结果页、记录页、字母训练、古诗训练、我的页。

## APP-L2-001 首次启动进入首页

- Layer: Flutter Widget Test
- Finder: `AppTestKeys.splashStart`
- Expected: 点击开始体验后显示首页今日训练主卡。

## APP-L2-002 启动页完成状态持久化

- Layer: AppState Unit Test
- Expected: `markSplashSeen()` 后重新创建状态可以恢复 `hasSeenSplash == true`。

## APP-L3-001 截图验收

- Layer: Screenshot UI Acceptance
- Expected: 22 张 PNG 可读、移动端尺寸为 393x852、非空白。
- Baseline diff: 当前版本先做截图健康门禁；后续有定稿基线图后再加入像素 diff、OCR 或 AI 视觉断言。
