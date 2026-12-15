# 倒计时小组件（Countdown Widget）

iOS 17+ 的自定义倒计时桌面小组件：标题、目标日期、表情、样式都可以在「编辑小组件」里改，不需要进 App。

- 八种样式：简约白 / 米白 / 浅灰 / 纯黑 / 墨绿 / 玻璃紫 / 夜蓝 / 暖橙
- 支持小号、中号、锁屏矩形三种尺寸
- 日期写法：`2027-03-20`、`2027/3/20`、`3-20`、`3月20日`
- 只显示还剩多少天，不显示时分秒
- 默认值为「省考倒计时」，目标日按 2027 年云南省考笔试预估日 3 月 20 日

## 构建

```bash
brew install xcodegen
xcodegen generate
open Countdown.xcodeproj
```

CI 通过 GitHub Actions（macos-15）打未签名 IPA，产物为 `Countdown.ipa`。

## 安装

用 Sideloadly / AltStore 等工具自签安装。小组件若在桌面搜不到，先在 App 里打开一次。
