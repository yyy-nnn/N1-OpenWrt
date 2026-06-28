# GitHub Actions 云编译使用指南

## 目录
- [准备工作](#准备工作)
- [步骤一：注册 GitHub 账号](#步骤一注册-github-账号)
- [步骤二：创建新仓库](#步骤二创建新仓库)
- [步骤三：上传文件](#步骤三上传文件)
- [步骤四：启用 Actions](#步骤四启用-actions)
- [步骤五：开始编译](#步骤五开始编译)
- [步骤六：下载固件](#步骤六下载固件)
- [常见问题](#常见问题)
- [高级配置](#高级配置)

---

## 准备工作

在开始之前，你需要准备：
- 一个邮箱地址（用于注册 GitHub）
- 稳定的网络连接
- 耐心（编译大约需要 2-4 小时）

---

## 步骤一：注册 GitHub 账号

如果你已经有 GitHub 账号，可以跳过这一步。

1. 访问 https://github.com
2. 点击 "Sign up" 按钮
3. 按照提示填写邮箱、用户名、密码
4. 验证邮箱
5. 完成注册

> 💡 **提示**: GitHub 是免费的，公开仓库无限使用。

---

## 步骤二：创建新仓库

1. 登录 GitHub 后，点击右上角的 "+" 号
2. 选择 "New repository"

3. 填写仓库信息：
   - **Repository name**: 随便起，比如 `N1-OpenWrt`
   - **Description**: 可选，比如 "斐讯N1 OpenWrt 固件编译"
   - **Public / Private**: 选择 Public（免费）或 Private 都可以
   - **Add a README file**: 不勾选（我们自己上传）
   - **Add .gitignore**: 不选
   - **Choose a license**: 不选

4. 点击 "Create repository"

---

## 步骤三：上传文件

创建好仓库后，你会看到一个空仓库页面。现在需要上传我们准备好的文件。

### 方法一：网页上传（最简单）

1. 在仓库页面，点击 "uploading an existing file" 链接
   - 或者点击 "Add file" → "Upload files"

2. 打开文件管理器，找到 `E:\N1\openwrt-build\` 目录

3. **重要**: 需要上传的文件包括：
   - `.config`
   - `diy.sh`
   - `README.md`
   - `QUICKSTART.md`
   - `FLASHING_GUIDE.md`
   - `USAGE.md`
   - `build.sh`
   - `Dockerfile`
   - `docker-compose.yml`
   - `.github` 文件夹（整个文件夹）

   > ⚠️ **注意**: `.github` 文件夹是隐藏文件夹，需要确保能看到隐藏文件。

4. 将所有文件和文件夹拖拽到网页的上传区域

5. 等待上传完成

6. 在页面底部填写提交信息：
   - "Add files via upload"（默认就可以）
   - 选择 "Commit directly to the main branch"

7. 点击 "Commit changes"

### 方法二：使用 Git 命令（适合有基础的用户）

如果你熟悉 Git 命令行：

```bash
# 1. 进入项目目录
cd E:\N1\openwrt-build

# 2. 初始化 git
git init
git add .
git commit -m "Initial commit"

# 3. 添加远程仓库（替换为你的仓库地址）
git remote add origin https://github.com/你的用户名/N1-OpenWrt.git

# 4. 推送
git branch -M main
git push -u origin main
```

---

## 步骤四：启用 Actions

上传文件后，需要启用 GitHub Actions。

1. 点击仓库顶部的 "Actions" 标签

2. 如果看到提示 "Workflows aren't being run"，点击 "I understand my workflows, go ahead and enable them"

3. 你应该能看到左侧有一个 workflow 叫 "斐讯N1 OpenWrt 固件编译"

> 💡 **提示**: 如果没看到 workflow，检查一下 `.github/workflows/build.yml` 文件是否正确上传了。

---

## 步骤五：开始编译

1. 在 Actions 页面，左侧选择 "斐讯N1 OpenWrt 固件编译"

2. 点击右侧的 "Run workflow" 按钮

3. 在弹出的窗口中，可以配置参数（一般保持默认即可）：
   - **source_repo**: 源码仓库地址，默认是 Lean 的 LEDE
   - **source_branch**: 源码分支，默认 master
   - **kernel_version**: 内核版本，默认 5.15.100

4. 点击 "Run workflow" 开始编译

5. 你会看到一个新的 workflow run 出现，状态是黄色的（表示正在运行）

6. 点击这个 run 可以查看详细进度

---

## 步骤六：下载固件

编译完成后（大约 2-4 小时），就可以下载固件了。

### 方法一：从 Artifacts 下载

1. 进入完成的 workflow run 页面
2. 滚动到页面底部
3. 在 "Artifacts" 部分找到 `OpenWrt_N1_firmware_xxx`
4. 点击下载
5. 解压下载的 zip 文件

### 方法二：从 Release 下载（如果启用了）

1. 点击仓库顶部的 "Releases"
2. 找到最新的 release
3. 在 "Assets" 部分下载固件文件

### 固件文件说明

下载后，你会得到以下类型的文件：

| 文件类型 | 说明 |
|----------|------|
| `openwrt_s905d_n1_*.img.gz` | **N1 专用固件，刷这个！** |
| `*rootfs*.tar.gz` | rootfs 包，用于二次打包 |
| `config.buildinfo` | 编译配置文件 |
| `version.txt` | 版本信息 |

> ✅ **你需要的是 `.img.gz` 结尾的文件，这是可以直接写入U盘的固件。**

---

## 常见问题

### Q: 编译失败了怎么办？

**A:**
1. 点击失败的 workflow run
2. 查看具体是哪一步失败了
3. 展开失败的步骤，查看错误日志
4. 根据错误信息排查问题

**常见失败原因：**
- 网络问题（下载源码包失败）→ 重新运行试试
- 磁盘空间不足 → 这个一般不会，GitHub 提供的空间足够
- 配置错误 → 检查 `.config` 文件

### Q: 编译需要多长时间？

**A:**
- 首次编译：大约 2-4 小时
- 后续编译：如果有缓存，会快一些
- GitHub Actions 有 6 小时的超时限制，一般都能在时间内完成

### Q: 可以中途取消编译吗？

**A:** 可以。进入 workflow run 页面，点击右上角的 "Cancel workflow"。

### Q: 每月可以免费编译多少次？

**A:**
- 公开仓库：无限次（但有使用时长限制，每月 2000 分钟左右，足够用了）
- 私有仓库：每月 2000 分钟免费额度

编译一次大约用 180-240 分钟，所以每月可以编译 8-10 次左右。

### Q: 可以定时自动编译吗？

**A:** 可以！配置文件中已经设置了每周日自动编译。
- 默认是每周日凌晨 2 点（北京时间）
- 如果不需要，可以修改 `build.yml` 中的 `schedule` 部分

### Q: 如何修改编译配置？

**A:**
1. 修改 `.config` 文件
2. 提交到 GitHub
3. 重新运行 workflow

或者可以使用 SSH 连接到 Actions 运行时，手动 `make menuconfig` 配置（需要高级设置）。

---

## 高级配置

### 修改自动编译时间

编辑 `.github/workflows/build.yml`，找到：

```yaml
schedule:
  - cron: '0 18 * * 6'
```

cron 表达式格式：`分 时 日 月 周`

- `0 18 * * 6` 表示每周六 18:00 UTC = 每周日 2:00 北京时间

**常用示例：**
- 每天凌晨2点：`0 18 * * *`
- 每周一凌晨2点：`0 18 * * 1`
- 每月1号凌晨2点：`0 18 1 * *`

### 添加更多软件包

编辑 `.config` 文件，添加你需要的软件包配置。

或者：
1. 本地编译环境中执行 `make menuconfig`
2. 选择需要的软件包
3. 保存配置
4. 将 `.config` 文件上传到 GitHub

### 使用其他源码

默认使用 Lean 的 LEDE 源码，你也可以使用其他源码：

- **官方 OpenWrt**: `https://github.com/openwrt/openwrt`
- **immortalwrt**: `https://github.com/immortalwrt/immortalwrt`

在运行 workflow 时修改 `source_repo` 参数即可。

### SSH 连接到 Actions 调试

如果需要调试，可以添加 SSH 连接功能：

在 workflow 中添加 tmate 步骤（需要自己研究一下）。

---

## 下一步

编译完成并下载固件后：

1. 参考 [刷机指南](FLASHING_GUIDE.md) 进行刷机
2. 首次登录后修改默认密码
3. 配置你的网络和插件

---

## 相关链接

- [GitHub Actions 文档](https://docs.github.com/cn/actions)
- [Lean's LEDE 源码](https://github.com/coolsnowwolf/lede)
- [PassWall 项目](https://github.com/xiaorouji/openwrt-passwall)
- [iStore 项目](https://github.com/linkease/istore)
- [amlogic-s9xxx-openwrt 打包工具](https://github.com/ophub/amlogic-s9xxx-openwrt)

---

祝你编译顺利！🎉

如果遇到问题，可以：
1. 先看常见问题
2. 搜索错误信息
3. 去相关项目的 Issues 查找
