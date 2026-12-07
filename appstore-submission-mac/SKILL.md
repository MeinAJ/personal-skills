---
name: appstore-submission-mac
description: '为 macOS 应用准备 Mac App Store 提交审核所需的全部资料：App 信息、年龄分级、价格与销售范围、App 隐私、版本文案（中英文副标题、推广文本、描述、关键词）、出口合规、审核备注、内购名称与审核截图、App 截图（合格尺寸）、隐私政策页与技术支持页，最后输出一份按 App Store Connect 页面顺序排列、可直接复制粘贴的 docs/appstore-submission.md。适用于用户说"提交 Mac App Store""上架 Mac 应用""准备审核资料""写 App Store 描述/关键词""做 Mac 截图""内购审核截图"等场景。只针对 macOS；iPhone、iPad 另有对应 skill。'
---

# Mac App Store 提交资料（macOS）

为一个 macOS App 准备 App Store Connect 审核要填的所有内容，并输出一份可以照着复制粘贴的文档。

**只针对 macOS。** iPhone、iPad 的截图尺寸和部分字段不同，不要用这个 skill。

## 原则

1. **先查代码，再写文案。** 隐私标签、加密声明、审核备注、描述里的功能和收费说明，都必须和 App 的实际行为一致。不要凭印象写。
2. **个人信息一律问用户，不猜。** 邮箱、网址、电话、地址、版权名、价格、销售地区都在运行中提示用户填写（见第 1 步）。
3. **所有文字都要检查长度。** 用 `scripts/check_lengths.py`，关键词按 UTF-8 字节算（中文每字 3 字节）。
4. **改代码前先征得同意。** 例如往 Info.plist 加加密声明、递增构建版本号。
5. **用户用中文交流时，回复用中文。**

## 文件

| 路径 | 用途 |
|---|---|
| `references/fields.md` | 每个页面的字段、字数限制、可选值、年龄分级、出口合规、欧盟 DSA、中国大陆备案 |
| `references/pitfalls.md` | 常见报错和坑：上传报错、换不了构建版本、截图尺寸、地址证明等 |
| `references/screenshots.md` | Mac 截图规范和截图流程 |
| `templates/appstore-submission.md` | 输出文档的骨架 |
| `templates/privacy.html` | 中英文隐私政策页模板 |
| `templates/support.html` | 中英文技术支持页模板 |
| `scripts/check_lengths.py` | 检查文案长度 |
| `scripts/winid.swift` | 找到某个进程的主窗口 ID，用于只截 App 自己的窗口 |
| `scripts/shot.sh` | 启动 App、把窗口调成 1280×800、只截这个窗口 |
| `scripts/compose.swift` | 把截图放到不透明背景上，输出指定尺寸的 JPEG（可裁剪） |
| `scripts/demo-icon.swift`、`scripts/stub.c` | 生成演示用的假应用（通用名称和图标），避免截图里出现其他品牌 |
| `examples/cleanmac-demo.sh` | 一个完整的演示数据生成脚本示例（磁盘清理类 App） |

## 工作流程

### 第 0 步：确认项目

找到 Xcode 项目（或 XcodeGen 的 `project.yml`），读出：

- Bundle ID、版本号（`MARKETING_VERSION`）、构建版本号（`CURRENT_PROJECT_VERSION`）、最低 macOS 版本、团队 ID
- `LSApplicationCategoryType`
- entitlements：是否沙盒、是否有 `network.client`、文件、照片、相机、麦克风、通讯录等权限
- Info.plist 里的 `NS*UsageDescription`、`ITSAppUsesNonExemptEncryption`、`NSHumanReadableCopyright`
- 是否有第三方 SDK（SPM、CocoaPods、Carthage、`Frameworks/`），尤其是统计、广告、崩溃上报
- StoreKit：产品 ID、类型、价格、试用（搜 `Product.products`、`.storekit` 文件）
- 是否有调试用的解锁开关，确认它不会进入 Release

把这些事实列给用户确认。

### 第 1 步：向用户收集信息

一次性列出问题，让用户回答。已经能从代码或之前对话里知道的，写出来让用户确认即可：

1. App 在 App Store Connect 里的名称（最多 30 字符，全球唯一）
2. 主要语言，以及要做哪些本地化（默认简体中文 + English (U.S.)）
3. 联系邮箱（支持页、隐私政策、审核联系人用）
4. 隐私政策网址、技术支持网址（还没有的话，用模板生成页面，见第 5 步）
5. 营销网址（可选）
6. 版权名（格式 `年份 名字`，例如 `2026 Zhang San`）
7. 审核联系人姓名和电话（带国家代码）
8. 价格：免费还是付费；内购方案和价格；基准国家或地区
9. 销售地区：是否包括中国大陆（需要 ICP 备案号，没有就先不选）
10. 是否在欧盟上架；如果上架，是否接受公开显示交易商的地址、电话、邮箱
11. 审核通过后：手动发布还是自动发布（建议手动）

没有得到回答的项，在输出文档里用 `（待填：xxx）` 标出来，不要编造。

### 第 2 步：代码层面的提交准备（需用户同意）

建议并在用户同意后修改：

- Info.plist 加 `ITSAppUsesNonExemptEncryption = NO`（只用系统加密、哈希、HTTPS 时属于豁免；用了自定义加密要如实声明）
- Info.plist 加 `NSHumanReadableCopyright`
- 如果已经上传过同一个构建版本号，**递增 `CURRENT_PROJECT_VERSION`**，否则无法上传
- 把占位的隐私政策网址换成真实网址
- 确认调试开关、测试解锁只在 Debug 中编译

改完要编译、跑测试，并检查 Release 包的 Info.plist 和二进制里没有调试开关。

### 第 3 步：写文案

按 `references/fields.md` 的规则写中英文：

- 副标题（30）、推广文本（170）、描述（4000）、关键词（100 字节）
- 描述末尾：有自动续期订阅时，必须写订阅规则、使用条款链接（默认用 Apple 标准 EULA）、隐私政策链接
- 审核备注：怎么测试、为什么要每个权限、哪些功能收费、怎么打开购买页、沙盒带来的特殊行为、正式版没有隐藏解锁
- 内购：每个产品的显示名称（30）和描述（45），中英文各一份

关键词不要重复 App 名称，不要写其他 App 或公司的名字。

写完运行：

```bash
python3 <skill>/scripts/check_lengths.py docs/appstore-submission.md
```

超长就改短，直到全部 OK。

### 第 4 步：截图

按 `references/screenshots.md` 操作。要点：

- 尺寸只能是 1280×800、1440×900、2560×1600、2880×1800 之一，JPEG 或 PNG，不能带透明通道
- 只截 App 自己的窗口（`scripts/shot.sh`），不要截整个屏幕，不要动用户屏幕上的其他东西
- 用演示数据，避免出现用户的真实文件和其他公司的应用名、图标
- 主要语言必须有截图，建议每种本地化各一套
- 内购审核截图：截 App 里真实的购买页，4 个方案一张图就够，同样不能带透明通道

截图前先确认用户此刻没在操作电脑，或只用后台截窗口的方式。截完关闭调试进程，取消调试版在 Launch Services 的登记，删掉演示数据。

### 第 5 步：网页（如果用户还没有）

用 `templates/privacy.html` 和 `templates/support.html` 生成页面，把 `{{...}}` 占位符换成真实内容。隐私政策的每一条都要对照第 0 步查到的事实，不能写 App 没有做的承诺。

告诉用户怎么部署（例如 nginx `location` 配置），部署后用 `curl` 检查网址能打开、内容是新版。HTTP 能用，但建议 HTTPS。

### 第 6 步：输出文档

以 `templates/appstore-submission.md` 为骨架，写到项目的 `docs/appstore-submission.md`。按 App Store Connect 的页面顺序：

1. App 信息（名称、副标题、类别、内容版权、年龄分级、隐私政策网址、欧盟 DSA）
2. 价格与销售范围
3. App 隐私
4. 构建版本与出口合规
5. 版本信息（截图、推广文本、描述、关键词、网址、版权）
6. App 审核信息（联系人、备注）
7. 内购和订阅
8. 发布方式与商务（付费 App 协议）
9. 提交前检查清单

### 第 7 步：回复用户

用中文简要说明：做了什么、文件在哪、改了哪些代码、哪些内容已验证、哪些还需要用户自己完成（例如上传新构建版本、上传网页、签协议、办备案、提交地址证明）。

## 用户在审核过程中遇到问题时

先查 `references/pitfalls.md`。没有的，搜索 Apple 官方文档和开发者论坛，引用来源。
