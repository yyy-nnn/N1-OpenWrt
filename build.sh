#!/bin/bash
#
# 斐讯N1 OpenWrt 一键编译脚本
# 包含 PassWall2、PassWall、mosdns、AdGuardHome、iStore
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的信息
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查是否为 root 用户
check_root() {
    if [ "$EUID" -eq 0 ]; then
        error "请不要使用 root 用户编译！"
        info "建议创建普通用户进行编译"
        exit 1
    fi
}

# 检查系统
check_system() {
    info "检查系统环境..."
    
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        info "操作系统: $PRETTY_NAME"
    else
        warning "无法检测操作系统版本"
    fi
    
    # 检查磁盘空间
    local disk_space=$(df -h . | awk 'NR==2 {print $4}' | sed 's/G//')
    info "剩余磁盘空间: ${disk_space}G"
    
    if (( $(echo "$disk_space < 30" | bc -l) )); then
        warning "磁盘空间不足30GB，编译可能会失败！"
    fi
    
    # 检查内存
    local mem_total=$(free -g | awk 'NR==2 {print $2}')
    info "系统内存: ${mem_total}G"
    
    if [ "$mem_total" -lt 4 ]; then
        warning "内存不足4GB，编译可能会失败！"
    fi
}

# 安装依赖
install_dependencies() {
    info "安装编译依赖..."
    
    sudo apt update
    
    sudo apt install -y \
        build-essential \
        asciidoc \
        binutils \
        bzip2 \
        gawk \
        gettext \
        git \
        libncurses5-dev \
        libz-dev \
        patch \
        unzip \
        zlib1g-dev \
        lib32gcc1 \
        libc6-dev-i386 \
        subversion \
        flex \
        uglifyjs \
        git-core \
        gcc-multilib \
        p7zip \
        p7zip-full \
        msmtp \
        libssl-dev \
        texinfo \
        libglib2.0-dev \
        xmlto \
        qemu-utils \
        upx \
        libelf-dev \
        autoconf \
        automake \
        libtool \
        autopoint \
        device-tree-compiler \
        u-boot-tools \
        curl \
        wget \
        nano \
        htop \
        bc \
        rsync \
        python3 \
        python3-pip
    
    success "依赖安装完成"
}

# 配置 Git
configure_git() {
    info "配置 Git..."
    
    git config --global user.name "Builder"
    git config --global user.email "builder@example.com"
    git config --global core.compression 0
    
    # 配置 Go 代理（加速国内编译）
    export GO111MODULE=on
    export GOPROXY=https://goproxy.cn,direct
    
    success "Git 配置完成"
}

# 克隆源码
clone_source() {
    local source_dir=${1:-"lede"}
    
    if [ -d "$source_dir" ]; then
        warning "源码目录已存在，是否更新？(y/n)"
        read -r answer
        if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
            info "更新源码..."
            cd "$source_dir"
            git pull
            cd ..
            success "源码更新完成"
        else
            info "使用现有源码"
        fi
    else
        info "克隆 Lean's LEDE 源码..."
        git clone --depth 1 https://github.com/coolsnowwolf/lede.git "$source_dir"
        success "源码克隆完成"
    fi
}

# 添加第三方 feed
add_feeds() {
    local source_dir=${1:-"lede"}
    
    info "添加第三方 feed 源..."
    
    cd "$source_dir"
    
    # 备份原始 feeds.conf.default
    if [ ! -f feeds.conf.default.bak ]; then
        cp feeds.conf.default feeds.conf.default.bak
    fi
    
    # 检查是否已经添加过
    if ! grep -q "passwall_packages" feeds.conf.default; then
        cat >> feeds.conf.default << 'EOF'

# PassWall 系列
src-git passwall_packages https://github.com/xiaorouji/openwrt-passwall-packages.git;main
src-git passwall https://github.com/xiaorouji/openwrt-passwall.git;main
src-git passwall2 https://github.com/xiaorouji/openwrt-passwall2.git;main

# iStore 应用商店
src-git istore https://github.com/linkease/istore.git;main

# mosdns
src-git mosdns https://github.com/sbwml/luci-app-mosdns.git;v5
EOF
        success "第三方 feed 源添加完成"
    else
        info "第三方 feed 源已存在"
    fi
    
    cd ..
}

# 更新 feeds
update_feeds() {
    local source_dir=${1:-"lede"}
    
    info "更新 feeds..."
    
    cd "$source_dir"
    
    ./scripts/feeds clean
    ./scripts/feeds update -a
    ./scripts/feeds install -a
    
    success "feeds 更新完成"
    
    cd ..
}

# 应用配置文件
apply_config() {
    local source_dir=${1:-"lede"}
    local config_file=${2:-".config"}
    
    info "应用配置文件..."
    
    if [ -f "$config_file" ]; then
        cp "$config_file" "$source_dir/.config"
        success "配置文件已应用"
    else
        warning "配置文件不存在，将使用默认配置"
        warning "请运行 'make menuconfig' 手动配置"
    fi
}

# 执行自定义脚本
run_diy() {
    local source_dir=${1:-"lede"}
    local diy_script=${2:-"diy.sh"}
    
    if [ -f "$diy_script" ]; then
        info "执行自定义脚本..."
        bash "$diy_script" "$source_dir"
        success "自定义脚本执行完成"
    fi
}

# 下载源码包
download_sources() {
    local source_dir=${1:-"lede"}
    local threads=${2:-"8"}
    
    info "下载源码包 (使用 ${threads} 线程)..."
    
    cd "$source_dir"
    
    make -j${threads} download V=s
    
    success "源码包下载完成"
    
    cd ..
}

# 开始编译
start_build() {
    local source_dir=${1:-"lede"}
    local threads=${2:-"1"}
    
    info "开始编译 (使用 ${threads} 线程)..."
    info "首次编译建议使用单线程，避免出错"
    
    cd "$source_dir"
    
    # 记录开始时间
    local start_time=$(date +%s)
    
    make -j${threads} V=s
    
    # 记录结束时间
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local hours=$((duration / 3600))
    local minutes=$(( (duration % 3600) / 60 ))
    
    success "编译完成！耗时: ${hours}小时${minutes}分钟"
    
    cd ..
}

# 查找编译产物
find_output() {
    local source_dir=${1:-"lede"}
    
    info "查找编译产物..."
    
    local output_dir="$source_dir/bin/targets/armvirt/64"
    
    if [ -d "$output_dir" ]; then
        success "编译产物目录: $output_dir"
        info "文件列表:"
        ls -lh "$output_dir" | grep -E "\.(img|bin|tar\.gz)" || echo "未找到固件文件"
    else
        error "未找到编译产物目录"
    fi
}

# 打包成 N1 可用的镜像
package_firmware() {
    local source_dir=${1:-"lede"}
    local kernel_version=${2:-"5.15.100"}
    
    info "打包 N1 固件..."
    
    # 检查打包工具
    if [ ! -d "amlogic-s9xxx-openwrt" ]; then
        info "克隆打包工具..."
        git clone --depth 1 https://github.com/ophub/amlogic-s9xxx-openwrt.git
    fi
    
    # 准备 openwrt 目录
    mkdir -p amlogic-s9xxx-openwrt/openwrt
    
    # 复制 rootfs
    local rootfs_file=$(ls "$source_dir"/bin/targets/armvirt/64/*rootfs*.tar.gz 2>/dev/null | head -1)
    
    if [ -z "$rootfs_file" ]; then
        error "未找到 rootfs 文件"
        return 1
    fi
    
    info "使用 rootfs: $rootfs_file"
    cp "$rootfs_file" amlogic-s9xxx-openwrt/openwrt/
    
    # 执行打包
    cd amlogic-s9xxx-openwrt
    
    sudo ./make -b s905d -k "$kernel_version"
    
    cd ..
    
    # 查找输出
    if [ -d "amlogic-s9xxx-openwrt/out" ]; then
        success "打包完成！输出目录: amlogic-s9xxx-openwrt/out"
        ls -lh amlogic-s9xxx-openwrt/out/
    else
        warning "打包可能失败，请检查输出"
    fi
}

# 显示帮助信息
show_help() {
    cat << 'EOF'
斐讯N1 OpenWrt 一键编译脚本

用法:
    ./build.sh [选项]

选项:
    all             完整编译流程（默认）
    deps            仅安装依赖
    clone           仅克隆源码
    feeds           仅更新 feeds
    config          仅配置 menuconfig
    download        仅下载源码包
    build           仅执行编译
    package         仅打包固件
    clean           清理编译环境
    help            显示帮助信息

示例:
    ./build.sh all          # 完整编译
    ./build.sh build        # 仅编译
    ./build.sh package      # 仅打包

注意:
    - 请确保有足够的磁盘空间（建议30GB以上）
    - 首次编译建议使用单线程
    - 编译时间较长（2-5小时），请耐心等待
EOF
}

# 主函数
main() {
    local action=${1:-"all"}
    local source_dir="lede"
    local config_file=".config"
    local diy_script="diy.sh"
    local build_threads="1"
    local download_threads="8"
    local kernel_version="5.15.100"
    
    case "$action" in
        all)
            check_root
            check_system
            install_dependencies
            configure_git
            clone_source "$source_dir"
            add_feeds "$source_dir"
            update_feeds "$source_dir"
            run_diy "$source_dir" "$diy_script"
            apply_config "$source_dir" "$config_file"
            download_sources "$source_dir" "$download_threads"
            start_build "$source_dir" "$build_threads"
            find_output "$source_dir"
            package_firmware "$source_dir" "$kernel_version"
            ;;
        deps)
            check_root
            install_dependencies
            ;;
        clone)
            check_root
            configure_git
            clone_source "$source_dir"
            ;;
        feeds)
            check_root
            add_feeds "$source_dir"
            update_feeds "$source_dir"
            ;;
        config)
            check_root
            cd "$source_dir"
            make menuconfig
            ;;
        download)
            check_root
            download_sources "$source_dir" "$download_threads"
            ;;
        build)
            check_root
            start_build "$source_dir" "$build_threads"
            find_output "$source_dir"
            ;;
        package)
            check_root
            package_firmware "$source_dir" "$kernel_version"
            ;;
        clean)
            info "清理编译环境..."
            cd "$source_dir"
            make clean
            success "清理完成"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            error "未知选项: $action"
            show_help
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"
