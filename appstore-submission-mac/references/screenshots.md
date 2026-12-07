# Mac App Store 截图

## 规范

- 16:10 横向，只接受 1280×800、1440×900、2560×1600、2880×1800
- JPEG 或 PNG，RGB，**不能带透明通道**
- 每种语言 1–10 张；主要语言必须有
- 截图要是 App 真实的界面，不要放其他品牌的名称、图标和商标

## 推荐张数和顺序

第一张最重要，放首页或最核心的功能。5–6 张就够：核心功能各一张，最后一张放有视觉效果的页面。

## 流程

### 1. 让 App 能直接打开到指定页面（只在 Debug 生效）

在 App 里加 `#if DEBUG` 的环境变量开关，例如：

- `APP_SCREEN=<页面>`：启动后直接切到某个页面
- `APP_AUTOSCAN=1`：自动开始扫描或加载
- `APP_DEMO_HOME=<目录>`：用演示数据代替真实数据
- `APP_EXPAND=1`：展开所有分组
- 语言：启动参数 `-AppleLanguages "(en)"`，或 App 自己的语言覆盖变量

先征得用户同意再改代码。完成后用 `strings` 检查 Release 包里没有这些变量名。

### 2. 准备演示数据

- 用通用的文件名、应用名（例如 Video Studio、Photo Lab），不用真实品牌
- 大文件用 `mkfile` 生成后再 `cp -c` 做 APFS 克隆，显示大小正常，几乎不占真实空间
- 克隆出来的文件内容相同，会被当成重复文件；需要不同内容时，往开头写入几个不同的字节
- 演示应用：`clang` 编译 `scripts/stub.c` 当可执行文件，`scripts/demo-icon.swift` 生成图标，`iconutil` 打包 icns，`codesign -s -` 签名后 `lsregister -f` 注册，否则 Finder 显示禁止图标
- 修改时间用 `touch -t` 分散成几天到几个月前
- 参考 `examples/cleanmac-demo.sh`
- 截完必须删除演示数据，并用 `lsregister -u` 取消演示应用的登记

### 3. 只截 App 自己的窗口

```bash
swiftc -O scripts/winid.swift -o /tmp/winid
swiftc -O scripts/compose.swift -o /tmp/compose
# shot.sh <可执行文件> <输出.png> <等待秒数> [KEY=VALUE ...]
scripts/shot.sh "build/.../MyApp.app/Contents/MacOS/MyApp" /tmp/shots/zh-1.png 5 APP_SCREEN=home
```

`shot.sh` 把窗口调成 1280×800 点，Retina 屏上得到 2560×1600 像素。只截这个窗口（`screencapture -l`），不会截到用户的其他窗口。

截图前确认用户没在操作电脑；不要模拟点击用户屏幕上的东西。

### 4. 输出 App Store 尺寸

```bash
/tmp/compose /tmp/shots/zh-1.png docs/screenshots/zh/1-home.jpg 2560 1600
# 裁剪：最后 4 个参数是 x y w h（输入图的像素坐标）
/tmp/compose in.png out.jpg 640 920 931 102 1016 1460
sips -g pixelWidth -g pixelHeight -g hasAlpha docs/screenshots/*/*.jpg
```

### 5. 检查

逐张查看：文字没有被截断、没有调试信息、没有真实的个人文件或其他品牌、语言正确、数字看起来合理（例如不要出现 "Zero KB"）。

查看图片时注意缓存：同名文件改过后再看，复制成新文件名再读。

## 内购审核截图

- 截 App 里真实的购买页，所有方案、价格、恢复购买、条款和隐私链接都在一张图里
- 先截 Mac 尺寸（2880×1800 或 2560×1600），被拒时再试 640×920（用 compose 裁剪购买弹窗）
- 价格要和 App Store Connect 里设置的一致，没有试用就不要出现"免费试用"
