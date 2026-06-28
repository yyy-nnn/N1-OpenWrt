# 快速开始指南

## 三种编译方式选择

### 方式一：GitHub Actions 云编译（最推荐，新手首选）

**优点**:
- 不需要高性能电脑
- 编译环境干净统一
- 可以定时自动编译
- 失败了可以随时重试

**步骤**:

1. **准备 GitHub 账号**
   - 如果没有，先去 https://github.com 注册一个

2. **创建新仓库**
   - 点击 GitHub 右上角的 "+" → "New repository"
   - 仓库名随便起，比如 `N1-OpenWrt`
   - 选择 Public 或 Private 都可以
   - 点击 "Create repository"

3. **上传文件**
   - 将本目录下的所有文件上传到新仓库
   - 包括：
     - `.github/workflows/build.yml`
     - `.config`
     - `diy.sh`
     - `README.md`
     - 其他你需要的文件

4. **启用 Actions**
   - 进入仓库的 "Actions" 标签页
   - 点击 "I understand my workflows, go ahead and enable them"
   - （如果有的话）

5. **开始编译**
   - 点击 "Actions" → 左侧选择 "斐讯N1 OpenWrt 固件编译"
   - 点击 "Run workflow" → 再次点击 "Run workflow"
   - 等待编译完成（大约2-4小时）

6. **下载固件**
   - 编译完成后，进入对应的 workflow run
   - 在 "Artifacts" 部分下载固件
   - 或者在 "Releases" 中下载（如果开启了上传到Release）

---

### 方式二：本地 Ubuntu 编译（适合有Linux基础的用户）

**推荐配置**:
- CPU: 4核以上
- 内存: 8GB以上
- 磁盘: 50GB以上空闲空间
- 系统: Ubuntu 20.04 或 22.04

**步骤**:

1. **安装 Ubuntu**
   - 可以用物理机、虚拟机、WSL2

2. **下载本项目文件**
   ```bash
   git clone <你的仓库地址>
   cd N1-OpenWrt
   ```

3. **给脚本加执行权限**
   ```bash
   chmod +x build.sh diy.sh
   ```

4. **开始一键编译**
   ```bash
   ./build.sh all
   ```

5. **等待编译完成**
   - 首次编译大约需要 2-5 小时
   - 取决于你的电脑性能

6. **获取固件**
   - 编译好的固件在 `amlogic-s9xxx-openwrt/out/` 目录下

---

### 方式三：Docker 编译（适合有Docker基础的用户）

**优点**:
- 环境隔离，不会污染本地系统
- 可以在任何支持Docker的系统上运行

**步骤**:

1. **安装 Docker**
   - Windows: 安装 Docker Desktop
   - Linux: 按官方文档安装

2. **拉取编译环境镜像**
   ```bash
   docker pull ubuntu:22.04
   ```

3. **启动容器并编译**
   ```bash
   docker run -it --name openwrt-build \
     -v $(pwd):/workspace \
     ubuntu:22.04 /bin/bash
   ```

4. **在容器内执行编译**
   ```bash
   cd /workspace
   apt update
   # 然后按照方式二的步骤执行
   ```

---

## 刷机快速指南

### 准备工作
- U盘一个（8GB以上，USB2.0/3.0都可以）
- 写盘工具：[balenaEtcher](https://www.balena.io/etcher/) 或 [Rufus](https://rufus.ie/)
- 网线一根
- 电脑一台

### 步骤

1. **下载固件**
   - 找到编译好的 `.img.gz` 文件
   - 例如：`openwrt_s905d_n1_xxx.img.gz`

2. **写入U盘**
   - 打开 balenaEtcher
   - 选择固件文件
   - 选择你的U盘
   - 点击 "Flash!"
   - 等待写入完成

3. **连接N1**
   - 将U盘插入N1**靠近HDMI**的USB口
   - 用网线连接N1和电脑（或交换机）
   - 给N1通电

4. **等待启动**
   - 首次启动大约需要 3-5 分钟
   - 期间不要断电

5. **访问管理界面**
   - 电脑设置IP为 `192.168.1.x` 网段（如 192.168.1.2）
   - 浏览器访问 `http://192.168.1.1`
   - 用户名：`root`
   - 密码：`password`

6. **修改默认密码（重要！）**
   - 登录后立即修改密码
   - 系统 → 管理权 → 路由器密码

7. **写入 eMMC（可选）**
   - U盘启动正常后，可以写入eMMC
   - 系统 → Amlogic 服务 → 安装 OpenWrt 到 eMMC
   - 或者 SSH 登录后执行：
     ```bash
     cd /root
     ./install-to-emmc.sh
     ```

---

## 常见问题

### Q: 编译失败了怎么办？
**A:**
- 检查网络连接（需要能访问GitHub）
- 检查磁盘空间是否足够
- 查看编译日志，搜索错误信息
- 试试单线程编译：`make -j1 V=s`

### Q: N1启动不了怎么办？
**A:**
- 确认U盘没问题，换个U盘试试
- 确认插的是靠近HDMI的USB口
- 确认固件是N1的（s905d）
- 重新写盘试试

### Q: 访问不了管理界面怎么办？
**A:**
- 确认电脑和N1在同一网段
- 用 `ping 192.168.1.1` 测试连通性
- 检查网线是否插好
- 等待更长时间（首次启动可能较慢）

### Q: 如何安装更多插件？
**A:**
- 方式一：在 iStore 应用商店中安装
- 方式二：系统 → 软件包 → 搜索安装
- 方式三：SSH 登录后用 opkg 命令安装

### Q: 如何更新固件？
**A:**
- 系统 → Amlogic 服务 → 在线更新
- 或者手动上传固件更新

---

## 下一步

- 阅读 [README.md](README.md) 了解更多详细信息
- 查看 [刷机指南](FLASHING_GUIDE.md) 了解详细刷机步骤
- 配置你的网络和插件

祝你使用愉快！🎉
