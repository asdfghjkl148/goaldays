# 小目标（GoalDays）

定目标、每天记一笔、自动算进度的 iPhone App（SwiftUI，iOS 16+，适配 iPhone 8 Plus / iPhone 14 Pro Max）。

## 功能
- 新建目标：名称、目标金额、多少天内完成（如 365 天）、开始日期；自动显示截止日期和平均每天要存多少
- 首页卡片：完成百分比、进度条、已存 / 目标、第几天 / 共几天、还剩多少天、今天记没记
- 详情页：大号百分比 + 进度条 + 还剩天数 + 建议每天存；当天输入「存了多少钱 + 备注」记一笔
- 记录按日期分组，显示当日合计，可删除单条记录；可编辑目标或删除目标
- 数据存在本地 Documents/goals.json，重启不丢

## 打包
推送到 main 后 GitHub Actions（macos-latest + xcodegen）自动出未签名 IPA：`GoalDays-unsigned.ipa`，并发布到 Release `build-<run_number>`。
