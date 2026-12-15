# 倒计时小组件（Countdown Widget）

iOS 17+ 的自定义倒计时桌面小组件：标题、目标日期、表情、样式都可以在「编辑小组件」里改，不需要进 App。

- 四种样式：玻璃紫 / 夜蓝 / 暖橙 / 纯黑
- 支持小号、中号、锁屏矩形三种尺寸
- 日期写法：`2027-01-01`、`2027/1/1`、`1-1`、`12月31日`
- 剩余不足一天时自动切换成「小时 / 分 / 秒」

## 构建

```bash
brew install xcodegen
xcodegen generate
open Countdown.xcodeproj
```

CI 通过 GitHub Actions（macos-15）打未签名 IPA，产物为 `Countdown.ipa`。

## 安装

用 Sideloadly / AltStore 等工具自签安装。小组件若在桌面搜不到，先在 App 里打开一次。
