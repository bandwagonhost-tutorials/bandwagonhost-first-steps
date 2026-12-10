#!/usr/bin/env bash
# 搬瓦工新机器体检：SSH 登录以后先跑一遍，看清系统、配置、网络加速和防火墙的现状。
# 用法：bash check.sh
# 只读，不安装任何东西，不改任何设置。AlmaLinux、Rocky、CentOS、Debian、Ubuntu 都能跑。

os=$(. /etc/os-release 2>/dev/null; echo "$NAME $VERSION_ID")
mem=$(free -h | awk '/^Mem:/{print $2" 总共，"$7" 可用"}')
disk=$(df -h / | awk 'NR==2{print $2" 总共，已用 "$5}')
cc=$(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null)
tz=$(timedatectl 2>/dev/null | awk -F': ' '/Time zone/{print $2}')
ports=$(ss -tlnH 2>/dev/null | awk '{print $4}' | sed 's/.*://' | sort -un | tr '\n' ' ')

if systemctl is-active --quiet firewalld 2>/dev/null; then fw="firewalld 运行中，放行的服务：$(firewall-cmd --list-services 2>/dev/null)"
elif command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q 'Status: active'; then fw="ufw 运行中"
else fw="没有运行防火墙"; fi

web="还没装"
command -v nginx >/dev/null 2>&1 && web="nginx $(nginx -v 2>&1 | sed 's#.*/##')"
command -v httpd >/dev/null 2>&1 && web="Apache"
[ -d /www/server/panel ] && web="$web（装了宝塔面板）"

echo "系统        $os"
echo "CPU         $(nproc) 核"
echo "内存        $mem"
echo "硬盘        $disk"
echo "BBR 加速    ${cc:-查不到}"
echo "时区        ${tz:-查不到}"
echo "防火墙      $fw"
echo "在监听的端口  $ports"
echo "网站服务    $web"
echo "----"
[ "$cc" = "bbr" ] && echo "BBR 已经开了，不用再装。" || echo "BBR 没开：执行 echo 'net.ipv4.tcp_congestion_control=bbr' >> /etc/sysctl.conf && sysctl -p"
case "$tz" in UTC*|Etc/UTC*) echo "时区是 UTC，日志时间比北京时间慢 8 小时。想改：timedatectl set-timezone Asia/Shanghai";; esac
case "$fw" in *firewalld*) echo "$fw" | grep -qw http || echo "防火墙没有放行 http。建站前执行：firewall-cmd --permanent --add-service=http --add-service=https && firewall-cmd --reload";; esac
[ "$web" = "还没装" ] && echo "还没有网站服务。照 README 第 4 步装 nginx，三条命令。"
exit 0
