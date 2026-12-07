# {{APP_NAME}} App Store 提交资料（macOS）

按 App Store Connect 的页面顺序排列。代码块里的内容可以直接复制粘贴。
`<!-- limit: ... -->` 标记供 `check_lengths.py` 检查字数，不用填进后台。
`（待填：…）` 是还需要你提供的信息。

- App 名称：{{APP_NAME}}
- Bundle ID：`{{BUNDLE_ID}}`
- 版本：{{VERSION}}，构建版本 {{BUILD}}
- 主要语言：{{PRIMARY_LANGUAGE}}；本地化：{{LOCALIZATIONS}}

---

## 1. App 信息（App Information）

| 项目 | 填写 |
|---|---|
| 名称 | <!-- limit: name --> `{{APP_NAME}}` |
| 副标题（简体中文） | <!-- limit: subtitle --> `{{SUBTITLE_ZH}}` |
| 副标题（English） | <!-- limit: subtitle --> `{{SUBTITLE_EN}}` |
| 主要类别 | {{PRIMARY_CATEGORY}} |
| 次要类别 | {{SECONDARY_CATEGORY}} |
| 内容版权 | {{CONTENT_RIGHTS}} |
| 隐私政策网址 | `{{PRIVACY_URL}}` |

### 年龄分级

| 问题组 | 选择 |
|---|---|
| App 内控制（家长控制、年龄验证） | {{…}} |
| 不受限制的网页访问 | {{…}} |
| 用户生成内容、消息与聊天 | {{…}} |
| 社交媒体相关问题 | {{…}} |
| 广告 | {{…}} |
| 成人主题、暴力、恐怖、脏话、酒精烟草药物、医疗、性与裸露 | {{…}} |
| 赌博、模拟赌博、随机奖励内购 | {{…}} |

预计结果：{{AGE_RATING}}

### 欧盟《数字服务法》交易商身份

{{DSA_SECTION}}
<!-- 交易商：地址（待填）、电话（待填，需验证）、邮箱 {{EMAIL}}（需验证），会公开显示；会要求地址证明。
     不在欧盟上架：写明在销售范围中取消欧盟 27 国。 -->

---

## 2. 价格与销售范围

| 项目 | 填写 |
|---|---|
| 价格 | {{PRICE}} |
| 销售范围 | {{TERRITORIES}} |
| 预订 | 不开启 |

{{CHINA_NOTE}}

---

## 3. App 隐私

- 数据收集：{{PRIVACY_CHOICE}}
- 依据：{{PRIVACY_EVIDENCE}}

---

## 4. 构建版本与出口合规

- 构建版本：{{BUILD}}（{{BUILD_NOTE}}）
- 出口合规：{{ENCRYPTION_NOTE}}

---

## 5. 版本信息（{{VERSION}}）

### 截图

尺寸 {{SCREENSHOT_SIZE}}，按文件名顺序上传：

| 顺序 | 简体中文 | English |
|---|---|---|
| 1 | `docs/screenshots/zh/1-….jpg` | `docs/screenshots/en/1-….jpg` |

### 推广文本

简体中文：

<!-- limit: promo -->
```
{{PROMO_ZH}}
```

English:

<!-- limit: promo -->
```
{{PROMO_EN}}
```

### 描述

简体中文：

<!-- limit: description -->
```
{{DESCRIPTION_ZH}}
```

English:

<!-- limit: description -->
```
{{DESCRIPTION_EN}}
```

### 关键词

简体中文：

<!-- limit: keywords -->
```
{{KEYWORDS_ZH}}
```

English:

<!-- limit: keywords -->
```
{{KEYWORDS_EN}}
```

### 此版本的新增内容（仅更新版本）

<!-- limit: whatsnew -->
```
{{WHATS_NEW}}
```

### 网址与版权

| 项目 | 填写 |
|---|---|
| 技术支持网址 | `{{SUPPORT_URL}}` |
| 营销网址 | {{MARKETING_URL}} |
| 版权 | `{{COPYRIGHT}}` |

---

## 6. App 审核信息

| 项目 | 填写 |
|---|---|
| 需要登录 | {{SIGN_IN}} |
| 联系人 | {{CONTACT_NAME}} |
| 电话 | {{CONTACT_PHONE}} |
| 邮箱 | `{{EMAIL}}` |

### 备注（英文，提交用）

<!-- limit: notes -->
```
{{REVIEW_NOTES_EN}}
```

中文版（留档）：

```
{{REVIEW_NOTES_ZH}}
```

---

## 7. App 内购买项目和订阅

### 订阅群组

| 项目 | 填写 |
|---|---|
| 参考名称 | `{{GROUP_NAME}}` |
| 显示名称（简体中文） | `{{GROUP_NAME_ZH}}` |
| 显示名称（English） | `{{GROUP_NAME_EN}}` |

### 产品

| 产品 ID | 类型 | 价格（基准：{{BASE_TERRITORY}}） | 其他 |
|---|---|---|---|
| `{{PRODUCT_ID}}` | {{TYPE}} | {{PRICE}} | {{TRIAL_OR_NOTE}} |

### 显示名称和描述

| 产品 | 简体中文名称 | 简体中文描述 | English 名称 | English 描述 |
|---|---|---|---|---|
| {{ID}} | <!-- limit: iapname --> `…` | <!-- limit: iapdesc --> `…` | <!-- limit: iapname --> `…` | <!-- limit: iapdesc --> `…` |

### 审核信息

- 截图：`docs/review/iap-paywall-2880x1800.jpg`（被拒时用 `iap-paywall-640x920.jpg`）
- 备注：`Open {{APP_NAME}} and click {{UNLOCK_BUTTON}} to see all plans.`

### 提交

在版本页"App 内购买项目和订阅"区域把所有产品加入本次提交。

---

## 8. 发布与商务

| 项目 | 选择 |
|---|---|
| 版本发布 | {{RELEASE}} |
| 商务 | 签署付费 App 协议，填写银行和税务信息 |

---

## 9. 提交前检查

- [ ] 隐私政策和技术支持网址能打开，内容是最新版
- [ ] 上传了构建版本 {{BUILD}}，处理完成，已在版本页选中
- [ ] 每种语言的截图都已上传
- [ ] 所有内购都有截图、名称、描述，并已加入版本提交
- [ ] 付费 App 协议已生效
- [ ] 欧盟交易商信息已验证（如在欧盟上架）
- [ ] 用沙盒测试账号测试过购买、恢复购买、到期
