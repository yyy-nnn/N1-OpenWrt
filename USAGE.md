# 使用说明

## 文件列表

| 文件名 | 说明 |
|--------|------|
| `README.md` | 详细的编译指南和说明文档 |
| `QUICKSTART.md` | 快速开始指南（新手推荐先看这个） |
| `FLASHING_GUIDE.md` | 详细的刷机指南 |
| `build.sh` | 一键编译脚本（Linux环境使用） |
| `.config` | OpenWrt 编译配置文件 |
| `diy.sh` | 自定义脚本（编译前执行） |
| `Dockerfile` | Docker 编译环境 |
| `docker-compose.yml` | Docker Compose 配置 |
| `.github/workflows/build.yml` | GitHub Actions 云编译配置 |

## 快速选择

### 新手用户
👉 推荐使用 **GitHub Actions 云编译**
- 不需要自己的电脑性能好
- 操作简单，点点鼠标就行
- 详细步骤看 `QUICKSTART.md`

### 有 Linux 基础的用户
👉 推荐使用 **本地编译**
- 可以自由修改和调试
- 详细步骤看 `README.md`
- 一键脚本：`./build.sh all`

### 有 Docker 基础的用户
👉 推荐使用 **Docker 编译**
- 环境隔离，不污染系统
- 详细步骤看下方的 Docker 部分

---

## Docker 编译使用方法

### 方式一：使用 Dockerfile 构建

```bash
# 1. 构建镜像
docker build -t openwrt-build .

# 2. 启动容器
docker run -it --name n1-openwrt-build \
  -v $(pwd):/workspace \
  openwrt-build /bin/bash

# 3. 在容器内编译
cd /workspace
chmod +x build.sh diy.sh
./build.sh all
```

### 方式二：使用 docker-compose

```bash
# 1. 启动容器
docker-compose run --rm build

# 2. 在容器内编译
cd /workspace
chmod +x build.sh diy.sh
./build.sh all
```

### 方式三：直接使用官方 SDK 镜像

```bash
# 拉取 SDK 镜像
docker pull openwrtorg/sdk:aarch64_cortex-a53

# 启动容器
docker run -it --rm \
  -v $(pwd):/home/build/openwrt \
  openwrtorg/sdk:aarch64_cortex-a53 \
  /bin/bash
```

---

## 配置文件说明

### .config 文件
这是 OpenWrt 的编译配置文件，包含了：
- 目标平台选择
- 软件包选择
- 功能开关

**修改方法**:
1. 可以直接编辑 `.config` 文件
2. 或者在源码目录执行 `make menuconfig` 图形化配置

**主要包含的软件包**:
- ✅ PassWall
- ✅ PassWall2
- ✅ mosdns
- ✅ AdGuardHome
- ✅ iStore
- ✅ Argon 主题
- ✅ 常用网络工具
- ✅ USB 存储支持

### diy.sh 脚本
自定义脚本，在编译前执行，可以用来：
- 修改默认配置
- 添加自定义文件
- 应用补丁
- 等等

**当前已包含的自定义**:
- 默认主机名：N1-OpenWrt
- 默认时区：Asia/Shanghai
- 自定义 banner
- 系统性能优化
- 开机自动扩容脚本

---

## 编译时间参考

| 编译方式 | 首次编译 | 增量编译 |
|----------|----------|----------|
| GitHub Actions | 2-4 小时 | 1-2 小时 |
| 本地（4核8G） | 3-5 小时 | 1-2 小时 |
| 本地（8核16G） | 2-3 小时 | 30-60 分钟 |
| Docker | 和本地差不多 | 和本地差不多 |

> 💡 **提示**: 首次编译较慢是因为需要下载所有源码包，后续编译会快很多。

---

## 固件默认信息

| 项目 | 默认值 |
|------|--------|
| IP 地址 | 192.168.1.1 |
| 子网掩码 | 255.255.255.0 |
| 用户名 | root |
| 密码 | password |
| 主机名 | N1-OpenWrt |
| 时区 | Asia/Shanghai |

> ⚠️ **重要**: 首次登录后请立即修改默认密码！

---

## 包含的主要插件

### 网络相关
- **PassWall**: 科学上网插件
- **PassWall2**: PassWall 升级版
- **mosdns**: DNS 分流工具
- **AdGuardHome**: 广告拦截
- **iStore**: 应用商店

### 系统工具
- **htop**: 系统监控
- **nano**: 文本编辑器
- **curl/wget**: 下载工具
- **tmux**: 终端复用

### 界面美化
- **Argon 主题**: 美观的管理界面主题

### 其他
- **USB 存储支持**: 支持 U 盘、移动硬盘
- **文件系统工具**: ext4、vfat 等
- **网络诊断工具**: ping、traceroute 等

---

## 如何添加更多软件包

### 方法一：修改 .config 文件
编辑 `.config`，添加或取消注释对应的配置项。

### 方法二：使用 make menuconfig
```bash
cd lede
make menuconfig
```
在图形界面中选择需要的软件包，保存退出。

### 方法三：编译后安装
固件刷好后，通过 iStore 或 opkg 命令安装：
```bash
opkg update
opkg install <包名>
```

---

## 常见问题

### Q: 编译报错怎么办？
**A:**
1. 先看错误信息，搜索一下
2. 试试 `make clean` 清理后重新编译
3. 检查磁盘空间是否足够
4. 检查网络是否正常（需要访问GitHub）

### Q: 编译出来的固件很大？
**A:**
- 可以在 menuconfig 中去掉不需要的软件包
- 使用 squashfs 格式比 ext4 小
- 可以去掉 IPv6 支持（如果不需要）

### Q: 如何减小固件体积？
**A:**
- 去掉不需要的软件包
- 去掉不需要的内核模块
- 使用 LuCI 的精简版本
- 去掉语言包（只保留中文）

### Q: 可以在 Windows 上编译吗？
**A:**
- 原生 Windows 不行
- 可以用 WSL2（Windows Subsystem for Linux）
- 可以用 Docker Desktop
- 推荐用 GitHub Actions 云编译

---

## 相关链接

### 源码项目
- [Lean's LEDE](https://github.com/coolsnowwolf/lede) - 常用的 OpenWrt 源码
- [官方 OpenWrt](https://github.com/openwrt/openwrt) - 官方源码

### 插件项目
- [PassWall](https://github.com/xiaorouji/openwrt-passwall)
- [PassWall2](https://github.com/xiaorouji/openwrt-passwall2)
- [iStore](https://github.com/linkease/istore)
- [mosdns](https://github.com/IrineSistiana/mosdns)

### 打包工具
- [amlogic-s9xxx-openwrt](https://github.com/ophub/amlogic-s9xxx-openwrt)
- [openwrt_packit](https://github.com/unifreq/openwrt_packit)

### 论坛社区
- [恩山论坛](https://www.right.com.cn/forum/)
- [OpenWrt 官方论坛](https://forum.openwrt.org/)

---

## 免责声明

1. 刷机有风险，请谨慎操作
2. 请确保你有一定的技术基础
3. 刷机前请备份重要数据
4. 因刷机造成的任何损失，作者不承担责任
5. 请遵守当地法律法规，合理使用这些工具

---

祝你使用愉快！🎉

如果这个项目对你有帮助，欢迎给个 Star ⭐
