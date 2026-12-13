# 搬瓦工新机器第一步：登录后的体检脚本，和从登录到建站每一步的真实输出

搬瓦工（BandwagonHost）的服务器买来以后，登录上去先做什么？这个仓库放了一个体检脚本和一份照着做的清单：从 SSH 登录到网站能打开，每一步的命令都在测试机上跑过，输出原样放在 [`outputs/`](outputs/) 里。还没买的，练手用 [40G KVM PROMO](https://www.bwg-cn88.com/24.html?f=gh-tut)（$52.99/半年）就够。

- `check.sh` 只读，不安装任何东西，不改任何设置
- AlmaLinux、Rocky、CentOS、Debian、Ubuntu 都能跑
- 建站用的是系统自带软件源里的 nginx，不用第三方一键脚本

## 1. 登录

在 KiwiVM 面板的主页面找到 Public IP address 和 SSH Port，在左侧 Root password reset 生成 root 密码，然后在自己电脑的终端里：

```bash
ssh root@你的IP -p 端口
```

## 2. 跑一遍体检

```bash
curl -fsSL https://raw.githubusercontent.com/bandwagonhost-tutorials/bandwagonhost-first-steps/main/check.sh | bash
```

下载不下来的，换这个办法：

```bash
git clone https://github.com/bandwagonhost-tutorials/bandwagonhost-first-steps.git
bash bandwagonhost-first-steps/check.sh
```

测试机（AlmaLinux 9）上的输出：

```text
系统        AlmaLinux 9.7
CPU         2 核
内存        1.0Gi 总共，728Mi 可用
硬盘        19G 总共，已用 8%
BBR 加速    bbr
时区        UTC (UTC, +0000)
防火墙      firewalld 运行中，放行的服务：cockpit dhcpv6-client ssh
在监听的端口  （SSH 端口）
网站服务    还没装
----
BBR 已经开了，不用再装。
时区是 UTC，日志时间比北京时间慢 8 小时。想改：timedatectl set-timezone Asia/Shanghai
防火墙没有放行 http。建站前执行：firewall-cmd --permanent --add-service=http --add-service=https && firewall-cmd --reload
还没有网站服务。照 README 第 4 步装 nginx，三条命令。
```

每一行怎么看：

<table>
<thead>
<tr><th width="119" align="left">这一行</th><th width="315" align="left">正常是什么样</th><th width="548" align="left">不正常怎么办</th></tr>
</thead>
<tbody>
<tr><td align="left">BBR 加速</td><td align="left"><code>bbr</code></td><td align="left">脚本会给出开启的命令，一行</td></tr>
<tr><td align="left">时区</td><td align="left">UTC 或你自己设的</td><td align="left">想要北京时间：<code>timedatectl set-timezone Asia/Shanghai</code></td></tr>
<tr><td align="left">防火墙</td><td align="left">没有运行，或放行的服务里有 ssh</td><td align="left">建站前放行 http 和 https</td></tr>
<tr><td align="left">在监听的端口</td><td align="left">只有 SSH 端口</td><td align="left">有不认识的端口，用 <code>ss -tlnp</code> 看是哪个程序</td></tr>
</tbody>
</table>

## 3. 改密码，更新系统

```bash
passwd                              # 改成自己记得住的强密码
dnf -y update                       # AlmaLinux / Rocky / CentOS
apt update && apt -y upgrade        # Debian / Ubuntu
```

## 4. 装 nginx，放上第一个网站

```bash
dnf -y install nginx
systemctl enable --now nginx
systemctl is-active nginx
```

```text
active
```

把仓库里的 [`nginx-site.conf`](nginx-site.conf) 放到 `/etc/nginx/conf.d/demo.conf`，把 `example.com` 换成你的域名，再放一个页面：

```bash
mkdir -p /var/www/demo
echo "<h1>我的第一个网站</h1>" > /var/www/demo/index.html
nginx -t && systemctl reload nginx
```

```text
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

在服务器上测：

```bash
curl -i -H "Host: example.com" http://127.0.0.1/
```

```text
HTTP/1.1 200 OK
Content-Type: text/html
<h1>我的第一个网站</h1>
```

## 5. 装了防火墙的，放行网站端口

体检显示“没有运行防火墙”的跳过这一步。

```bash
firewall-cmd --permanent --add-service=http --add-service=https
firewall-cmd --reload
firewall-cmd --list-services
```

```text
cockpit dhcpv6-client http https ssh
```

最后把域名的 A 记录指向服务器 IP。带截图的完整教程见 [搬瓦工教程目录](https://www.bwhguide.com/tutorials/)。

## 仓库里有什么

<table>
<thead>
<tr><th width="327" align="left">文件</th><th width="675" align="left">内容</th></tr>
</thead>
<tbody>
<tr><td align="left"><a href="check.sh"><code>check.sh</code></a></td><td align="left">体检脚本</td></tr>
<tr><td align="left"><a href="nginx-site.conf"><code>nginx-site.conf</code></a></td><td align="left">最简单的站点配置</td></tr>
<tr><td align="left"><a href="outputs/check.txt"><code>outputs/check.txt</code></a></td><td align="left">体检脚本在测试机上的输出</td></tr>
<tr><td align="left"><a href="outputs/steps.txt"><code>outputs/steps.txt</code></a></td><td align="left">第 4、5 步每条命令在测试机上的输出</td></tr>
</tbody>
</table>

## 在售套餐

> [!TIP]
> **拿不准就选线路优先的 40G CN2 GIA-E：CN2 GIA 线路，晚高峰也稳，多个机房能免费换。** 价格优先选 40G KVM PROMO（年付 $99.99）；配置优先选 80G KVM PROMO（4 GB 内存，月付 $19.99）。

<!-- 推荐套餐三张卡：由 businesses/bwg/github/cards.py 生成，改内容改 cards.json -->
<table>
<thead>
<tr><th width="400" align="center">价格优先</th><th width="400" align="center">⭐ 线路优先 · 推荐</th><th width="400" align="center">配置优先</th></tr>
</thead>
<tbody>
<tr><td align="center">40G KVM PROMO</td><td align="center"><b>40G CN2 GIA-E</b></td><td align="center">80G KVM PROMO</td></tr>
<tr><td align="center">$52.99&nbsp;/&nbsp;半年</td><td align="center"><b>$89.99&nbsp;/&nbsp;季</b></td><td align="center">$19.99&nbsp;/&nbsp;月</td></tr>
<tr><td align="center">2 GB 内存 · 40 GB 硬盘</td><td align="center"><b>2 GB 内存 · 40 GB 硬盘</b></td><td align="center">4 GB 内存 · 80 GB 硬盘</td></tr>
<tr><td align="center">普通线路 · 2 TB/月</td><td align="center"><b>CN2 GIA 线路 · 2000 GB/月</b></td><td align="center">普通线路 · 3 TB/月</td></tr>
<tr><td align="center">年付 $99.99，月均 8.3 美元</td><td align="center"><b>晚高峰也稳，可免费换机房</b></td><td align="center">月付 $19.99，不续即停</td></tr>
<tr><td align="center"><a href="https://www.bwg-cn88.com/24.html?f=gh-tut">查看购买页</a></td><td align="center"><b><a href="https://www.bwg-cn88.com/9.html?f=gh-tut">👉 查看购买页</a></b></td><td align="center"><a href="https://www.bwg-cn88.com/25.html?f=gh-tut">查看购买页</a></td></tr>
</tbody>
</table>

价格和库存以购买页为准。要更大的配置，看[全部在售方案](https://www.bwg-cn88.com/all.html?f=gh-tut)。

## 许可

脚本和配置按 [MIT](LICENSE) 许可发布，可以自由使用和修改。
