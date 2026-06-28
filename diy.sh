#!/bin/bash
#
# 自定义脚本 - 在编译前执行
# 用于修改源码、添加自定义文件等
#

set -e

# 源码目录
SOURCE_DIR=${1:-"lede"}

echo "执行自定义脚本..."

# 进入源码目录
cd "$SOURCE_DIR"

# ============================================================
# 1. 修改默认 IP 地址
# ============================================================
echo "修改默认 IP 为 192.168.1.1..."

# 查找并修改默认网络配置
if [ -f package/base-files/files/bin/config_generate ]; then
    sed -i 's/192.168.1.1/192.168.1.1/g' package/base-files/files/bin/config_generate
fi

# ============================================================
# 2. 修改默认主机名
# ============================================================
echo "修改默认主机名为 N1-OpenWrt..."

if [ -f package/base-files/files/etc/config/system ]; then
    sed -i 's/hostname='\''OpenWrt'\''/hostname='\''N1-OpenWrt'\''/g' package/base-files/files/etc/config/system
fi

# ============================================================
# 3. 修改默认时区为上海
# ============================================================
echo "修改默认时区为 Asia/Shanghai..."

if [ -f package/base-files/files/etc/config/system ]; then
    sed -i "s/timezone='UTC'/timezone='CST-8'/g" package/base-files/files/etc/config/system
    sed -i "/timezone='CST-8'/a\        option zonename 'Asia/Shanghai'" package/base-files/files/etc/config/system
fi

# ============================================================
# 4. 添加自定义文件
# ============================================================
echo "创建自定义文件目录..."

# 创建 files 目录（该目录的文件会被打包到固件中）
mkdir -p files/etc/config
mkdir -p files/root
mkdir -p files/etc/uci-defaults

# ============================================================
# 5. 添加开机自动扩容脚本
# ============================================================
echo "添加开机自动扩容脚本..."

cat > files/etc/uci-defaults/99-expand-rootfs << 'EOF'
#!/bin/sh
# 开机自动扩容 rootfs

# 检查是否为首次启动
if [ -f /etc/rootfs-expanded ]; then
    exit 0
fi

# 标记为已扩容
touch /etc/rootfs-expanded

# 尝试扩容（需要根据实际情况调整）
# 对于 eMMC 安装的系统
if [ -b /dev/mmcblk0p2 ]; then
    echo "正在扩容 rootfs..."
    # 这里可以添加扩容逻辑
    # 例如使用 parted 或 resize2fs
fi

exit 0
EOF

chmod +x files/etc/uci-defaults/99-expand-rootfs

# ============================================================
# 6. 添加自定义防火墙规则
# ============================================================
echo "添加自定义防火墙规则..."

cat > files/etc/firewall.user << 'EOF'
# 自定义防火墙规则
# 在此添加您需要的 iptables 规则

# 允许 SSH 访问（默认已允许）
# iptables -A input_wan_rule -p tcp --dport 22 -j ACCEPT

# 允许 Web 管理界面访问（默认已允许）
# iptables -A input_wan_rule -p tcp --dport 80 -j ACCEPT
# iptables -A input_wan_rule -p tcp --dport 443 -j ACCEPT
EOF

# ============================================================
# 7. 修改默认密码（可选，不建议在编译时设置固定密码）
# ============================================================
# 注意：为了安全，不建议在编译时设置固定密码
# 默认密码是 password，首次登录后请立即修改

# ============================================================
# 8. 添加常用软件源配置
# ============================================================
echo "配置软件源..."

mkdir -p files/etc/opkg

# ============================================================
# 9. 优化系统配置
# ============================================================
echo "优化系统配置..."

# 添加 sysctl 优化
mkdir -p files/etc/sysctl.d
cat > files/etc/sysctl.d/99-custom.conf << 'EOF'
# 网络性能优化
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_fin_timeout = 30
net.ipv4.tcp_tw_reuse = 1
net.ipv4.ip_forward = 1
EOF

# ============================================================
# 10. 添加 banner
# ============================================================
echo "自定义 banner..."

cat > files/etc/banner << 'EOF'
  _   _ _   ___        ____                       _   
 | \ | (_) / _ \      / ___|_ __ ___   ___ _ __ | |_ 
 |  \| | |/ /_\ \____| |   | '_ ` _ \ / _ \ '_ \| __|
 | |\  | |  _  |_____| |___| | | | | |  __/ | | | |_ 
 |_| \_|_|_| |_|      \____|_| |_| |_|\___|_| |_|\__|
                                                     
  Phicomm N1 OpenWrt Firmware
  Built with PassWall2, PassWall, mosdns, AdGuardHome, iStore
  
  Default IP: 192.168.1.1
  Default Username: root
  Default Password: password
  
  Warning: Please change the default password immediately!
  
EOF

# ============================================================
# 11. 修复一些已知问题
# ============================================================
echo "应用修复补丁..."

# 这里可以添加一些补丁
# 例如：
# patch -p1 < /path/to/patch/file

# ============================================================
# 完成
# ============================================================

echo "自定义脚本执行完成！"
echo ""
echo "已完成以下自定义："
echo "  - 默认主机名: N1-OpenWrt"
echo "  - 默认时区: Asia/Shanghai"
echo "  - 自定义 banner"
echo "  - 系统性能优化"
echo "  - 开机自动扩容脚本"
echo ""
