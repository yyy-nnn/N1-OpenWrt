# 斐讯N1 OpenWrt 编译指南

本指南将帮助你编译一个包含 PassWall2、PassWall、mosdns、AdGuardHome、iStore 的斐讯N1 OpenWrt 固件。

## 硬件信息
- **芯片**: Amlogic S905D (ARM64 / aarch64)
- **内存**: 2GB DDR3
- **存储**: 8GB eMMC
- **网口**: 千兆以太网

## 编译方式

### 方式一：本地编译（推荐 Ubuntu 20.04/22.04）

#### 1. 安装依赖

```bash
sudo apt update
sudo apt install -y build-essential asciidoc binutils bzip2 gawk gettext git \
    libncurses5-dev libz-dev patch unzip zlib1g-dev lib32gcc1 libc6-dev-i386 \
    subversion flex uglifyjs git-core gcc-multilib p7zip p7zip-full msmtp \
    libssl-dev texinfo libglib2.0-dev xmlto qemu-utils upx libelf-dev autoconf \
    automake libtool autopoint device-tree-compiler u-boot-tools
```

#### 2. 下载源码

```bash
git clone https://github.com/coolsnowwolf/lede.git
cd lede
```

#### 3. 添加第三方 feed 源

编辑 `feeds.conf.default` 文件，在末尾添加：

```
# PassWall 系列
src-git passwall_packages https://github.com/xiaorouji/openwrt-passwall-packages.git;main
src-git passwall https://github.com/xiaorouji/openwrt-passwall.git;main
src-git passwall2 https://github.com/xiaorouji/openwrt-passwall2.git;main

# iStore 应用商店
src-git istore https://github.com/linkease/istore.git;main

# mosdns
src-git mosdns https://github.com/sbwml/luci-app-mosdns.git;v5
```

#### 4. 更新和安装 feeds

```bash
./scripts/feeds update -a
./scripts/feeds install -a
```

#### 5. 配置编译选项

```bash
make menuconfig
```

在配置界面中选择：

**目标平台**:
- Target System → Amlogic Meson64
- Subtarget → Meson S905
- Target Profile → Phicomm N1

**基础配置**:
- Target Images → 勾选 `ext4` 和 `squashfs`
- Kernel modules → USB Support → 勾选相关USB支持
- Kernel modules → Network Devices → 勾选相关网卡驱动

**必需软件包**:
- LuCI → Applications →
  - `luci-app-passwall`
  - `luci-app-passwall2`
  - `luci-app-istore`
  - `luci-app-mosdns`
  - `luci-app-adguardhome`

- Network →
  - `passwall`
  - `passwall2`
  - `mosdns`
  - `adguardhome`

**其他推荐软件包**:
- LuCI → Themes → `luci-theme-argon` (推荐主题)
- Utilities → `htop` `curl` `wget` `nano`

#### 6. 下载源码包

```bash
make -j8 download V=s
```

#### 7. 开始编译

```bash
# 首次编译建议使用单线程
make -j1 V=s

# 后续编译可使用多线程（根据CPU核心数调整）
# make -j$(nproc) V=s
```

#### 8. 编译完成

编译完成后，固件位于 `bin/targets/armvirt/64/` 目录下。

---

### 方式二：使用 GitHub Actions 云编译

详见 `.github/workflows/build.yml` 配置文件。

**优点**:
- 不需要本地高性能电脑
- 编译环境干净统一
- 可以自动定时编译

**使用方法**:
1. Fork 本仓库到你的 GitHub 账号
2. 进入仓库的 Actions 页面
3. 启用 Workflows
4. 手动触发编译或等待定时触发

---

### 方式三：使用 Docker 编译

#### 1. 拉取编译环境镜像

```bash
docker pull openwrtorg/sdk:aarch64_cortex-a53
```

#### 2. 启动容器并编译

```bash
docker run -it --rm -v $(pwd)/openwrt:/home/build/openwrt \
    openwrtorg/sdk:aarch64_cortex-a53 /bin/bash
```

---

## 固件打包（生成 N1 可用的 img 镜像）

编译出的是 rootfs 包，还需要打包成 N1 可用的完整镜像。

### 使用 ophub/amlogic-s9xxx-openwrt 打包

```bash
# 克隆打包工具
git clone https://github.com/ophub/amlogic-s9xxx-openwrt.git
cd amlogic-s9xxx-openwrt

# 创建 openwrt 目录并放入编译好的固件
mkdir -p openwrt
cp ../lede/bin/targets/armvirt/64/*rootfs*.tar.gz openwrt/

# 执行打包
sudo ./make -b s905d -k 5.15.100
```

**参数说明**:
- `-b s905d`: 指定芯片型号（斐讯N1使用s905d）
- `-k 5.15.100`: 指定内核版本

打包完成后，固件位于 `out/` 目录下。

---

## 刷机方法

### 准备工作
- U盘一个（建议8GB以上）
- balenaEtcher 或 Rufus 写盘工具
- 双公头USB线（可选，用于线刷）

### U盘启动方式

1. 使用 balenaEtcher 将 `.img.gz` 固件写入U盘
2. 将U盘插入N1靠近HDMI的USB口
3. 通电启动，等待3-5分钟
4. 电脑连接N1的网口，访问 `192.168.1.1`
5. 默认账号：`root`，密码：`password`

### 写入 eMMC

U盘启动确认正常后，可以将系统写入eMMC：

```bash
# 进入系统后执行
cd /root
./install-to-emmc.sh
```

或者在 LuCI 界面中使用 `luci-app-amlogic` 插件进行操作。

---

## 软件包说明

### PassWall
- 功能强大的科学上网插件
- 支持多种协议：Shadowsocks、V2Ray、Trojan、Xray等
- 支持分流、负载均衡、节点订阅

### PassWall2
- PassWall 的升级版
- 更好的性能和稳定性
- 支持 sing-box 内核

### mosdns
- DNS 转发器
- 支持 DNS 分流、缓存、过滤
- 可与 PassWall 配合实现智能DNS

### AdGuardHome
- 广告拦截和隐私保护工具
- 支持自定义过滤规则
- 可作为 DNS 服务器使用

### iStore
- OpenWrt 应用商店
- 一键安装各种插件
- 简化软件包管理

---

## 常见问题

### 1. 编译失败怎么办？
- 确保依赖安装完整
- 检查网络连接（需要访问GitHub）
- 尝试使用 `make -j1 V=s` 单线程编译查看详细错误
- 清理后重新编译：`make clean && make dirclean`

### 2. 编译时间太长？
- 首次编译通常需要2-5小时（取决于电脑性能）
- 后续增量编译会快很多
- 推荐使用 GitHub Actions 云编译

### 3. 固件启动失败？
- 检查U盘是否正常
- 尝试更换USB口（N1有两个USB口，靠近HDMI的是USB2.0）
- 确认固件版本是否对应N1（s905d）

### 4. 如何添加更多软件包？
- 在 `make menuconfig` 中勾选需要的软件包
- 或者编译完成后通过 opkg 安装

---

## 参考资源

- [Lean's LEDE 源码](https://github.com/coolsnowwolf/lede)
- [PassWall 项目](https://github.com/xiaorouji/openwrt-passwall)
- [PassWall2 项目](https://github.com/xiaorouji/openwrt-passwall2)
- [iStore 项目](https://github.com/linkease/istore)
- [Amlogic S9xxx OpenWrt 打包工具](https://github.com/ophub/amlogic-s9xxx-openwrt)
- [mosdns 项目](https://github.com/IrineSistiana/mosdns)
