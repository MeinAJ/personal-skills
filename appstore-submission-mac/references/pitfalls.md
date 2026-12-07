# 常见问题（macOS 提交）

## 上传时报 `IDEDistribution.DistributionAppRecordProviderError error 0`

Xcode 在 App Store Connect 找不到 App 记录，自己创建也失败。按顺序排查：

1. 在 App Store Connect 手动新建 App：平台勾 **macOS**；套装 ID 选和项目完全一致的 Bundle ID（下拉框没有就先到 developer.apple.com 的 Identifiers 注册）；名称被占用时换一个
2. 开发者网站和 App Store Connect 顶部有没有未接受的协议
3. Xcode > Settings > Accounts 退出再登录；确认角色是 Account Holder 或 Admin；同一 Apple ID 属于多个团队时确认选对了团队
4. 还不行：Organizer > Distribute App > App Store Connect > **Export**，用 Transporter 上传，报错更具体

## 上传后版本页选不到新的构建版本

1. 只归档不会上传：Organizer 里选中归档 > Distribute App > App Store Connect > Upload
2. 处理中：TestFlight 标签页显示"正在处理"，一般 5–30 分钟，完成后会收到邮件
3. 版本页已经挂了旧构建版本：鼠标移到那一行，点"−"移除，再添加新的，然后存储
4. 已提交审核：先"从审核中移除"，再换
5. 状态"无效"：看苹果邮件里的原因

已填写的版本信息（描述、截图等）属于版本，不属于构建版本，换构建版本不会丢失。

## 上传被拒：构建版本号重复

同一个版本号下，构建版本号（`CFBundleVersion`）必须递增。改 `CURRENT_PROJECT_VERSION` 后重新归档。

## 每次上传都问加密

Info.plist 加 `ITSAppUsesNonExemptEncryption = NO`（仅限豁免用途）。

## "缺少 App 预览"

App 预览是视频，可选。必填的是截图。如果提示 1024×1024，那是内购推广图片，也可选。

## 截图上传失败

- 尺寸必须是 1280×800、1440×900、2560×1600、2880×1800 之一
- 不能带透明通道：用 `compose.swift` 输出 JPEG，或用 `sips -g hasAlpha` 检查
- 内购审核截图如果 Mac 尺寸被拒，有开发者反馈 640×920 可以通过

## 欧盟 DSA：要求上传地址证明

一份能证明你使用这个地址的文件：
- 身份证（地址就是户籍地址时最省事，正反面）
- 近 3 个月的水电燃气、宽带账单
- 近 3 个月的银行或信用卡账单
- 房产证、租房合同、居住证

要求：姓名和开发者账号一致；地址和填写的一致（英文或拼音对应即可）；清晰完整；与地址无关的金额、卡号可以打码，姓名、地址、日期要露出。审核要几天，期间欧盟显示"无法销售"。

## 中国大陆显示无法上架

需要 ICP 备案号和 AI / 安全评估声明，见 `fields.md`。

## 沙盒应用的行为限制（写进审核备注）

- 不能 `terminate()` 其他应用（返回 false），只能提示用户自己退出
- 不能移动 root 所有的 `.app`（App Store 或 pkg 安装的应用），只能提示用户在访达中删除
- 只能访问用户通过打开面板授权的文件夹（security-scoped bookmark）

## 付费页在 Xcode 外显示"暂无可用方案"

内购产品还没在 App Store Connect 创建，或还没处理完。Xcode 里运行时用 `.storekit` 配置文件测试。

## 订阅相关审核被拒的常见原因

- 描述里没写订阅规则或没有使用条款链接
- 购买页没有恢复购买、使用条款、隐私政策链接
- 购买页没有清楚显示价格和周期
- 内购没有和版本一起提交
