# 📱《动物园大乱斗》手机横屏 APK 云端一键打包教程（免费 · 0 本机安装）

本目录 `android-apk/` 是一套**完整、开箱即编译的原生 Android 横屏 WebView 工程**，已内置：
- 强制横屏全屏沉浸模式（`sensorLandscape` + 全面屏/刘海屏适配 + 对局期间屏幕常亮 + 返回键防误触双击退出）
- AndroidX `WebViewAssetLoader` 本地 HTTPS 安全容器（完美支持 `localStorage` 本地存档、`Blob URL` 图片加速、**6 位房间号跨省云中继联机**与单指触控拖拽）
- 全部游戏资源已自动拆分为 `< 20 MB` 文件（`index.html`、`data-core.js`、`data-bgm.js`），完美符合 GitHub 网页上传单文件 ≤ 25 MB 的要求！

---

## ☁️ 方法一：GitHub 云端免费自动编译 APK（推荐，约 2～3 分钟出包）

### 第 1 步：新建一个 GitHub 仓库
1. 登录 [https://github.com](https://github.com)，点右上角 **+** → **New repository**。
2. 仓库名填 `zoo-brawl-apk`（Public 或 Private 都可以，免费账号每月有 2000 分钟免费云端编译额度），点 **Create repository**。

### 第 2 步：上传 `android-apk` 文件夹里的全部内容
- **如果电脑装了 Git（最省事）**：在 `android-apk` 文件夹里打开终端依次执行：
  ```bash
  git init
  git add .
  git commit -m "Initial Android APK project"
  git branch -M main
  git remote add origin https://github.com/你的用户名/zoo-brawl-apk.git
  git push -u origin main
  ```
- **如果电脑没装 Git（纯网页上传）**：
  1. 在新仓库页面点 **uploading an existing file**；
  2. 把 `android-apk` 文件夹里的**全部文件与子文件夹**（注意包含 `.github` 隐藏文件夹！如果 Windows 没显示 `.github`，请在文件资源管理器勾选「查看 → 隐藏的项目」）直接拖进网页上传；
  3. 点页面底部 **Commit changes** 提交。

### 第 3 步：下载云端自动编译好的 `.apk`
1. 上传完成后，点仓库顶部的 **Actions** 页签，你会看到名为 **Build Android APK** 的任务正在自动运行（约 2～3 分钟变绿 ✅）。
2. 点进变绿的任务，拉到页面最下方 **Artifacts** 区域，点击 **`动物园大乱斗-手机横屏联机版-APK`** 下载压缩包。
3. 解压后得到 **`动物园大乱斗-手机横屏联机版.apk`**，直接发到安卓手机点击安装（首次安装允许「未知来源应用」）即可畅玩！

---

## 💻 方法二：使用 Android Studio 本机编译
如果你电脑安装了 **Android Studio**：
1. 打开 Android Studio → **Open** → 选择本 `android-apk` 文件夹；
2. 等待 Gradle 自动同步完成；
3. 点顶部菜单 **Build → Build Bundle(s) / APK(s) → Build APK(s)**，生成的安装包位于 `app/build/outputs/apk/debug/app-debug.apk`。

---

## 🔄 后续游戏更新后如何更新 APK？
只需双击本目录的 **`同步最新手机版到APK工程.bat`**，会自动重新打包最新手机横屏版并更新 `app/src/main/assets/`，重新推送/上传到 GitHub 即可再次云端出新 APK！
