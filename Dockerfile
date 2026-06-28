# OpenWrt 编译环境 Dockerfile
# 基于 Ubuntu 22.04

FROM ubuntu:22.04

LABEL maintainer="N1-OpenWrt-Builder"
LABEL description="OpenWrt build environment for Phicomm N1"

# 设置环境变量
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Shanghai

# 设置时区
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# 更新软件源并安装编译依赖
RUN apt-get update && apt-get install -y \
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
    lib32gcc-s1 \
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
    upx-ucl \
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
    python3-pip \
    sudo \
    locales \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 设置中文支持
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# 配置 Git
RUN git config --global user.name "Builder" && \
    git config --global user.email "builder@example.com" && \
    git config --global core.compression 0

# 配置 Go 代理（加速国内编译）
ENV GO111MODULE=on
ENV GOPROXY=https://goproxy.cn,direct

# 创建工作目录
RUN mkdir -p /workspace
WORKDIR /workspace

# 创建非 root 用户（OpenWrt 编译不建议用 root）
RUN useradd -m builder && \
    echo "builder ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    chown -R builder:builder /workspace

# 切换到 builder 用户
USER builder

# 配置 bash
RUN echo "export PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '" >> ~/.bashrc

# 欢迎信息
RUN echo 'echo "========================================"' >> ~/.bashrc && \
    echo 'echo "  OpenWrt 编译环境"' >> ~/.bashrc && \
    echo 'echo "  目标设备: 斐讯N1 (S905D)"' >> ~/.bashrc && \
    echo 'echo "========================================"' >> ~/.bashrc && \
    echo 'echo ""' >> ~/.bashrc && \
    echo 'echo "快速开始:"' >> ~/.bashrc && \
    echo 'echo "  1. 一键编译: ./build.sh all"' >> ~/.bashrc && \
    echo 'echo "  2. 仅配置: make menuconfig"' >> ~/.bashrc && \
    echo 'echo "  3. 仅编译: make -j\$(nproc)"' >> ~/.bashrc && \
    echo 'echo ""' >> ~/.bashrc

# 默认启动命令
CMD ["/bin/bash"]
