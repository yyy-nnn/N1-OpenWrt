# 🚀 GitHub Actions 云编译 - 5 分钟快速上手

## 第 1 步：注册 GitHub 账号（如果没有）
👉 https://github.com

## 第 2 步：创建新仓库
1. 点击右上角 "+" → "New repository"
2. 仓库名：`N1-OpenWrt`（随便起）
3. 选择 Public
4. 点击 "Create repository"

## 第 3 步：上传文件
1. 在新仓库页面，点击 "uploading an existing file"
2. 打开 `E:\N1\openwrt-build\` 文件夹
3. **全选所有文件和文件夹**（包括隐藏的 `.github` 文件夹）
4. 拖拽到网页上传区域
5. 点击底部 "Commit changes"

> ⚠️ **重要**: 确保 `.github` 文件夹也上传了！

## 第 4 步：启用 Actions
1. 点击仓库顶部的 "Actions" 标签
2. 如果看到提示，点击 "I understand my workflows, go ahead and enable them"

## 第 5 步：开始编译
1. 左侧选择 "斐讯N1 OpenWrt 固件编译"
2. 点击 "Run workflow" → 再次点击 "Run workflow"
3. 等待 2-4 小时 ☕

## 第 6 步：下载固件
1. 进入完成的 workflow run
2. 滚动到底部，下载 Artifacts
3. 解压，找到 `.img.gz` 文件

## 第 7 步：刷机
参考 `FLASHING_GUIDE.md` 刷机指南

---

## 📦 固件默认信息

| 项目 | 值 |
|------|-----|
| IP 地址 | 192.168.1.1 |
| 用户名 | root |
| 密码 | password |

> ⚠️ 首次登录请立即修改密码！

---

## ✅ 包含的插件

- PassWall
- PassWall2
- mosdns
- AdGuardHome
- iStore
- Argon 主题
- 常用网络工具

---

## ❓ 遇到问题？

详细说明看 `GITHUB_ACTIONS_GUIDE.md`

或者：
1. 查看 workflow 的日志
2. 搜索错误信息
3. 重新运行一次试试

---

## ⏰ 编译时间

大约 2-4 小时，耐心等待就好～

编译过程中你可以关掉网页，它会在后台自动运行。
