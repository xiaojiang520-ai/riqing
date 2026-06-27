# 日清 (RiQing)

> 日清事,日清账 —— 简约风的每日任务 + 记账 + 资产 + 笔记 PWA

一个单文件 HTML 实现的个人效率工具,所有功能都装在 `index.html` 这一个文件里。

## ✨ 功能

- ✅ **任务管理** —— 今日 / 今年 / 本月,带优先级、截止日期、逾期提醒
- 🍅 **番茄钟** —— 可自定义专注/休息时长,可关联任务
- 💰 **记账** —— 收入/支出、自动算结余、近 6 月柱状图、本月分类饼图
- 📊 **预算管理** —— 分类月预算,超支自动警告
- 🔁 **固定支出** —— 房租/订阅等每月自动入账
- 💎 **资产管理** —— 现金/银行卡/支付宝/微信/投资/房产/负债,支持**分期账单**
- 📝 **笔记** —— 6 种颜色、搜索、置顶
- 🎨 **个性化** —— 5 套主题色 + 暗色模式
- 💾 **数据** —— 备份/恢复 JSON、云同步
- 📱 **PWA** —— 装到手机桌面像原生 APP,离线可用

## 🚀 快速使用

### 在线版(零安装)

直接打开网页就能用:
[riqing.app](https://wmp4v3gfpzpf.space.minimaxi.com)

### 安装为 APP

**安卓 / Chrome:**
1. 用 Chrome 打开上面链接
2. 菜单 → "添加到主屏幕" 或 "安装应用"

**iPhone / Safari:**
1. Safari 打开链接
2. 分享 → "添加到主屏幕"

**Windows / Mac:**
1. Chrome/Edge 打开
2. 地址栏右侧"安装"图标

### 本地运行

```bash
# Python 3
python3 -m http.server 8080
# 浏览器打开 http://localhost:8080

# Node.js
npx serve .

# 或者直接双击 index.html 也行
```

## 📦 文件结构

```
.
├── index.html              # 主程序(单文件,所有 HTML/CSS/JS 都在这)
├── manifest.webmanifest    # PWA 配置
├── sw.js                   # Service Worker(离线缓存)
├── icon.svg                # 矢量图标
├── icon-{48,72,96,...}.png # 各尺寸 PNG 图标
├── README.md
├── LICENSE
└── .gitignore
```

## 💾 数据存储

所有数据存在浏览器 `localStorage`,键名 `rq_*`:

- `rq_tasks_today / year / month` —— 任务
- `rq_finance` —— 记账
- `rq_assets` —— 资产
- `rq_notes` —— 笔记
- `rq_budgets` —— 预算
- `rq_recurring` —— 固定支出
- `rq_pomo` —— 番茄钟状态
- `rq_settings` —— 主题/番茄钟时长

**清空浏览器数据 = 清空所有数据**,记得定期备份!

## 🛠️ 技术栈

- 纯 HTML + CSS + JavaScript
- 无任何依赖、无构建步骤
- 用 `localStorage` 做本地存储
- 用 `Service Worker` 做离线缓存
- 响应式设计,移动端优先

## 📱 自己出 APK

参考 [`build.sh`](./build.sh) 脚本,需要环境:
- JDK 17
- Android SDK(build-tools 34.0.0, platforms;android-34)

## 📄 License

MIT
