# Agent Notes

- UI 自动化入口：`npm run ui:layers`
- 主流程截图：`build/ui-automation/web-cdp/screenshots`
- Allure 结果：`build/ui-automation/allure-results`
- Allure HTML：`build/ui-automation/allure-report/index.html`
- 关键交互请优先使用 `lib/testing/app_test_keys.dart` 中的 `ValueKey<String>`，并通过 `Semantics.identifier` 暴露给 Flutter Web。
- 新增页面按钮时，先加 Key，再补 YAML 用例和自动化脚本点击步骤。
