<div align="center">

# 瑶瑶影视桌面客户端

**网站转桌面应用 · Windows 原生壳 · WebView2 驱动 · 免安装绿色版**

[![Windows 10/11](https://img.shields.io/badge/Windows-10%20%7C%2011%20x64-0078D4?logo=windows&logoColor=white)](#-常见问题)
[![Wails v3](https://img.shields.io/badge/Wails-v3-BB4C51?logo=wails&logoColor=white)](https://v3alpha.wails.io/)
[![Go](https://img.shields.io/badge/Go-1.25-00ADD8?logo=go&logoColor=white)](https://go.dev/)
[![WebView2](https://img.shields.io/badge/WebView2-Evergreen-5C2D91?logo=microsoftedge&logoColor=white)](https://developer.microsoft.com/microsoft-edge/webview2/)

[在线观影](https://igateway.top/apps/yaoyao/) · [界面预览](#-界面预览) · [一键打包](#-一键打包) · [常见问题](#-常见问题)

</div>

---

## 这是什么

瑶瑶影视 Desktop 把 [瑶瑶影视在线影站](https://igateway.top/apps/yaoyao/) 变成一个真正的 **Windows 桌面应用**：从任务栏 / 开始菜单直接打开，关窗后驻留系统托盘，二次启动自动唤回窗口——像本地播放器软件一样观影，而不是多开一个浏览器标签页。

基于 **Wails v3** 纯远程壳架构：主窗口直接加载站点，无嵌入前端、无本地业务逻辑，安装包仅 ~10 MB。

## 🎬 关于瑶瑶影视

[瑶瑶影视](https://igateway.top/apps/yaoyao/) 是一个**在线影视门户**，开箱即看、无需注册：

- 🎞️ **多频道分类**：电影、电视剧、综艺、动漫等频道，海报墙式浏览
- 🏆 **豆瓣榜单**：集成豆瓣热门榜单，高分好片一目了然
- 🔍 **即搜即看**：关键词搜索直达影片详情与播放页
- ❤️ **收藏与历史**：登录后可收藏影片、续播历史记录
- 🌐 **中英双语**：中文 / English 界面一键切换

## ✨ 功能特性

| 特性 | 说明 |
|------|------|
| 🪟 原生窗口 | WebView2 渲染远程站点，默认 1440×900，最小 800×600 |
| 📌 托盘常驻 | 关窗不退出，隐藏到系统托盘；右键菜单支持"显示主窗口 / 在浏览器打开 / 退出" |
| 🔁 单实例 | 二次启动唤回首实例窗口，杜绝多开 |
| 🔐 登录态保留 | 固定 WebView2 用户数据目录（`%APPDATA%\yyfilm\webview2`），登录状态与播放历史持久保存 |
| 🖼️ 应用图标 | winres 资源嵌入，exe / 任务栏 / 标题栏全场景高清图标（品牌色珊瑚陶土 + 播放三角） |
| 📦 一键打包 | `npm run package` 产出绿色单文件 exe，无需安装器 |

## 🖼️ 界面预览

| 首页 | 电视剧频道 | 详情播放 |
| :---: | :---: | :---: |
| <img src="docs/shots/home.jpg" width="300"/> | <img src="docs/shots/channel.jpg" width="300"/> | <img src="docs/shots/detail.jpg" width="300"/> |

> 桌面端实截（1440×900 主窗口）。

## 🚀 一键打包

```powershell
npm run package       # 或 go run ./tools/build
# 产出 bin\yyfilm-desktop.exe
```

首次构建自动：生成图标（`scripts/icon.png` → 多尺寸 ICO）→ 生成 `.syso` 资源（`tc-hib/winres` 纯 Go）→ Go 编译，全部由 `tools/build` 编排，增量构建、无 pwsh 与外部工具依赖。

## 🛠️ 开发调试

```powershell
npm run dev          # go run .（无窗口参数，可见控制台输出）
npm run vet          # go vet ./...
npm run start        # 启动已构建的 exe
```

调试版（可开 WebView2 devtools，右键检查）：

```powershell
go build -trimpath -ldflags '-s -w -H=windowsgui' -o bin\yyfilm-debug.exe .
```

## 📁 目录结构

```
yyfilm-desktop/
├── main.go               # 入口
├── desktop/app.go        # 窗口 + 托盘 + 单实例 + 关窗隐藏
├── desktop/assets/       # 应用图标（mkicon 生成，不入库）
├── tools/mkicon/         # 图标生成器（纯 Go：icon.png → 多尺寸高清 ICO）
├── tools/build/          # 一键构建器（图标 → syso → go build，替代 build.ps1）
├── scripts/icon.png      # 图标源图（品牌图形，可替换为方形 ≤256px PNG）
└── package.json          # npm 脚本入口
```

## 🏷️ 发布

GitHub Actions 自动编译：push main 触发构建验证（artifact 保留 14 天），打 `v*` tag 自动创建 Release 附带 exe：

```powershell
git tag v1.0.0
git push origin v1.0.0
```

## ❓ 常见问题

**和直接用浏览器打开有什么区别？**
独立窗口 + 独立进程，任务栏直达；关窗驻留托盘不丢会话；单实例防止重复打开；不与浏览器标签页、扩展、缓存互相干扰。

**支持哪些系统？**
仅 Windows。依赖 WebView2 运行时（Win11 自带，Win10 若缺失会自动引导安装）。

**数据（登录态 / 播放历史）存在哪里？**
`%APPDATA%\yyfilm\webview2`——删除该目录即完全重置应用数据。

---

<div align="center">

在线观影，桌面体验 · [立即打开瑶瑶影视](https://igateway.top/apps/yaoyao/)

</div>
