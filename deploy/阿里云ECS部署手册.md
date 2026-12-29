# 实验室设备预约与借用管理系统 —— 阿里云 ECS 部署手册

> 适用版本：RuoYi-Vue 3.9.3 二次开发（实验室设备预约与借用管理系统）
> 目标环境：阿里云 ECS + Ubuntu 22.04 / 24.04 LTS
> 配套文件：`deploy/config`、`deploy/nginx`、`deploy/systemd`、`deploy/scripts`、`deploy/docker`

---

## 一、部署架构

```
用户浏览器（PC / 手机）
        │  HTTP 80 / HTTPS 443
        ▼
┌──────────────────────────────────────────────┐
│ 阿里云 ECS（Ubuntu 22.04，2 核 4G）            │
│                                              │
│  Nginx（80/443）                              │
│   ├─ /static/**       → /opt/lab-equip/web/dist 静态资源（长缓存 + gzip_static）
│   ├─ /                → /opt/lab-equip/web/dist/index.html（SPA history 回退）
│   └─ /prod-api/**     → http://127.0.0.1:8080/（反向代理，去掉 /prod-api 前缀）
│                                              │
│  Spring Boot 后端（systemd 服务 lab-equip）    │
│   └─ 仅监听 127.0.0.1:8080，外网不可直连        │
│        │                    │                │
│        ▼                    ▼                │
│   MySQL 8（3306 本机）   Redis（6379 本机）    │
│   数据库 lab_equip       登录令牌 / 缓存        │
│                                              │
│  cron 每日 02:00 → /opt/lab-equip/backup/db   │
└──────────────────────────────────────────────┘
```

**安全设计要点**：后端只绑定 `127.0.0.1:8080`；MySQL、Redis 不对公网开放；安全组只放行 22 / 80 / 443；生产配置通过环境变量注入数据库密码与 Token 密钥；Druid 监控页与 Swagger 文档在生产关闭；Nginx 禁止访问隐藏文件及 `.sql/.bak/.log/.env`。

---

## 二、上线前准备

### 2.1 生成发布目录（本地 Windows 执行）

```powershell
cd C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库
# 只组装已有的 jar 与 dist（如用最近一次编译产物）
powershell -ExecutionPolicy Bypass -File deploy\scripts\make_release.ps1
# 或者先重新编译前后端再组装（推荐发版前执行）
powershell -ExecutionPolicy Bypass -File deploy\scripts\make_release.ps1 -Build
```

生成 `GitHub仓库\release\` 目录，结构如下：

| 路径 | 说明 |
|---|---|
| `app/ruoyi-admin.jar` | 后端可执行 jar（约 91 MB） |
| `web/dist.tar.gz` | 前端生产构建产物压缩包（Vite `dist`） |
| `config/application.yml` | 生产配置（全部敏感项用环境变量占位） |
| `config/logback.xml` | 日志配置（日志目录 `/opt/lab-equip/logs`） |
| `sql/ry_20261117.sql` | RuoYi 基础库（用户、菜单、字典、角色） |
| `sql/quartz.sql` | 定时任务表（逾期自动标记任务） |
| `sql/lab_equip_business.sql` | 实验室业务表结构 + 基线数据（6 间实验室、30 台设备、7 个账号、44 条预约、22 条借用、9 条报修、登录/操作日志；已关闭登录验证码） |
| `nginx/lab-equip.conf` | Linux Nginx 站点配置 |
| `systemd/lab-equip.service` | 后端 systemd 服务单元 |
| `scripts/deploy_all.sh` | 一键部署脚本 |
| `scripts/backup_db.sh` | 数据库每日备份脚本 |

### 2.2 使用前确认

- 服务器操作系统为 **Ubuntu 22.04 / 24.04**（脚本自动 apt 安装 JDK 21、MySQL 8、Redis、Nginx）；
- 云服务器为 **Linux 系统**，部署脚本为 Bash 脚本，不支持 Windows Server；
- 数据库基线中演示账号密码均为 `admin123`（`admin`、`labadmin`、`teacher01`、`student01`~`student05`），**正式对外上线后必须立即修改**。

---

## 三、阿里云 ECS 购买与网络配置

### 3.1 选型建议（学生实训演示场景）

| 项目 | 建议配置 | 说明 |
|---|---|---|
| 产品 | 云服务器 ECS | 活动机 / 学生专享机更划算，具体价格以阿里云官网为准 |
| 地域 | 华北 2（北京）或华北 3（张家口） | 离河南新乡近，延迟低 |
| 实例规格 | 2 vCPU / 4 GiB 内存（如经济型 e / 通用算力型 u1） | 后端 JVM `-Xmx1g`，MySQL + Redis + Nginx 合计 4G 足够 |
| 镜像 | Ubuntu 22.04 LTS 或 24.04 LTS 64 位 | 与一键部署脚本配套 |
| 系统盘 | 40 GiB ESSD Entry 起步 | 系统 + 数据库 + 备份 |
| 公网带宽 | 3~5 Mbps 按固定带宽（或按使用流量） | 演示够用；主要是静态资源与 JSON 接口 |
| 登录凭证 | 自定义密码或 SSH 密钥对 | 建议密钥；密码登录时密码要足够复杂 |

### 3.2 安全组配置（控制台 → 实例 → 安全组 → 入方向）

| 端口 | 协议 | 授权对象 | 用途 |
|---|---|---|---|
| 22 | TCP | 建议只填自己当前公网 IP（如 `x.x.x.x/32`），临时演示可 `0.0.0.0/0` | SSH 远程登录 |
| 80 | TCP | `0.0.0.0/0` | HTTP 访问与证书申请 |
| 443 | TCP | `0.0.0.0/0` | HTTPS 访问 |

**不要放行 8080、3306、6379**：后端只监听本机回环地址，MySQL 与 Redis 只供本机使用，从网络层杜绝外网直连数据库与接口。

### 3.3 域名与 ICP 备案（可选）

- 阿里云中国大陆地域服务器绑定域名提供 Web 服务，域名需完成 **ICP 备案**（阿里云备案系统提交，通常 1~2 周）；
- 仅用 `http://<ECS 公网 IP>` 做课程演示时可直接访问，无需备案；
- 域名 DNS 解析：在域名解析控制台添加 A 记录，主机记录 `lab`（或 `@`）指向 ECS 公网 IP，等待解析生效（`ping`/`nslookup` 验证）。

---

## 四、首次部署步骤

### 4.1 上传发布目录

```bash
# 在自己电脑的 PowerShell / cmd 中执行（把 IP 换成你的 ECS 公网 IP）
scp -r C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\release root@<ECS公网IP>:/tmp/lab-equip-release
```

也可以使用 WinSCP / Xftp / FinalShell 等工具把 `release` 文件夹上传为 `/tmp/lab-equip-release`。

### 4.2 SSH 登录并执行一键部署

```bash
ssh root@<ECS公网IP>

# 首次执行（域名可写 _ 表示直接 IP 访问；如果已有域名写域名，如 lab.example.com）
sudo bash /tmp/lab-equip-release/scripts/deploy_all.sh _ 

# 如果域名后面才买，可随时改 /etc/nginx/conf.d/lab-equip.conf 中的 server_name 后执行：
#   nginx -t && systemctl reload nginx
```

`deploy_all.sh` 会依次完成：

1. 检查并自动安装 JDK 21（JRE）、MySQL 8、Redis、Nginx（Ubuntu `apt`）；
2. 创建系统用户 `labequip` 与目录 `/opt/lab-equip/{app,web,config,logs,uploadPath,backup,scripts}`；
3. 复制后端 jar、解压前端 dist、安装配置与 systemd 服务；
4. 首次运行生成 `/opt/lab-equip/config/.env`（数据库密码 `LabEquip@随机6字节`、Token 密钥 64 位随机十六进制，权限 600）；
5. 创建数据库 `lab_equip` 与专用账号 `lab_equip`（只授权 `lab_equip.*`），首次自动导入 3 个 SQL 文件并 `FLUSHDB` 清理 Redis；
6. 启动 `lab-equip` 服务并等待 8080 就绪；
7. 写入 Nginx 配置 `/etc/nginx/conf.d/lab-equip.conf`、移除默认站点、`nginx -t` 并重载；
8. 写入 `/etc/cron.d/lab-equip-backup`，每天 02:00 自动备份数据库（保留 14 天）；
9. 自检 `/prod-api/captchaImage` 与首页状态码。

> 再次执行脚本（更新发布）：只会替换 jar / 前端 dist / 配置并重启，**不会**覆盖数据库；如果确实要重置数据库，追加 `--reimport` 参数（会覆盖业务数据，谨慎）。

### 4.3 验证部署结果

在浏览器打开 `http://<ECS公网IP>`（或域名）：

- 登录页正常加载，使用 `admin / admin123` 登录；
- 统计看板显示 6 台在库/已预约/借出等 KPI（30 台设备、在册资产总值 ¥45.49 万）、待审批 12 条、逾期 2 条、6 个图表；
- 设备台账页面点击「导出台账」可下载 xlsx；
- 学生账号 `student03 / admin123` 登录可看到「我的进度」「我的最近预约」面板；
- 直接在地址栏输入 `http://<ECS公网IP>/lab/dashboard` 刷新不出现 404。

服务器端可执行快速检查：

```bash
systemctl status lab-equip --no-pager
systemctl status nginx --no-pager
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1/prod-api/captchaImage
ss -lnt | grep -E ':80 |:8080 '
```

### 4.4 首次上线必做安全动作

1. 登录系统后在「系统管理 → 用户管理」修改 `admin` 及演示账号密码（或删除不用的演示账号）；
2. 查看 `/opt/lab-equip/config/.env` 并妥善保存（数据库密码、Token 密钥），**不要发到群里或提交到代码仓库**；
3. 安全组确认只开放 22 / 80 / 443；
4. 可选：修改 MySQL `root` 密码（Ubuntu 默认 root 走 socket 认证，外部本就无法登录）。

---

## 五、HTTPS 证书（域名解析生效后）

```bash
# 安装 certbot
apt-get update && apt-get install -y certbot python3-certbot-nginx

# 自动申请证书并修改 Nginx 配置（把域名换成已解析到本机的域名）
certbot --nginx -d lab.example.com

# 验证自动续期
certbot renew --dry-run
```

- 阿里云安全组放行 443 端口；
- certbot 会自动在 80 端口 server 块中加入 301 跳转与 443 SSL 配置；
- 证书 90 天自动续期（certbot 自带 systemd timer，可 `systemctl list-timers | grep certbot` 检查）；
- 如需手工配置，可参考 `deploy/nginx/lab-equip.conf` 末尾的 HTTPS 示例块，证书路径通常为 `/etc/letsencrypt/live/<域名>/fullchain.pem` 与 `privkey.pem`。

---

## 六、日常运维

### 6.1 常用命令

| 操作 | 命令 |
|---|---|
| 查看后端状态 | `systemctl status lab-equip --no-pager` |
| 重启后端 | `systemctl restart lab-equip` |
| 查看后端控制台日志 | `tail -f /opt/lab-equip/logs/console.log` |
| 查看业务日志 | `tail -f /opt/lab-equip/logs/sys-info.log` / `sys-error.log` |
| 查看 Nginx 日志 | `tail -f /var/log/nginx/lab-equip.access.log` / `lab-equip.error.log` |
| 重载 Nginx | `nginx -t && systemctl reload nginx` |
| 查看端口监听 | `ss -lntp` |
| 查看磁盘/内存 | `df -h` / `free -m` |
| 查看备份 | `ls -lh /opt/lab-equip/backup/db/` |

### 6.2 手工备份与恢复

```bash
# 手工备份（脚本自动读取 /opt/lab-equip/config/.env）
/opt/lab-equip/scripts/backup_db.sh

# 恢复备份（先停后端，避免写入冲突）
systemctl stop lab-equip
gunzip -c /opt/lab-equip/backup/db/lab_equip_20261228_020001.sql.gz | mysql -uroot lab_equip
redis-cli -n 0 FLUSHDB
systemctl start lab-equip
```

建议定期把备份文件通过 `scp` 下载到本地或上传到阿里云 OSS，避免 ECS 故障导致备份同盘丢失。

### 6.3 发布更新（迭代发版）

```powershell
# 本地：重新编译并组装发布目录
powershell -ExecutionPolicy Bypass -File deploy\scripts\make_release.ps1 -Build
scp -r C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\release root@<ECS公网IP>:/tmp/lab-equip-release
```

```bash
# 服务器：保留数据库，仅更新程序并重启
sudo bash /tmp/lab-equip-release/scripts/deploy_all.sh <域名或公网IP>
```

回滚思路：`deploy_all.sh` 覆盖前可先 `cp` 备份旧 jar 与 `web/dist`；数据库恢复用 `backup/db` 下最新备份。

### 6.4 性能与资源

- 默认 JVM 参数 `-Xms512m -Xmx1g`，2 核 4G 实例足够；如并发增大，可编辑 `/etc/systemd/system/lab-equip.service` 调整 `-Xmx` 后 `systemctl daemon-reload && systemctl restart lab-equip`；
- 前端静态资源启用 `gzip_static` 与 30 天强缓存，首屏只需传输约 300~500 KB 压缩后资源；
- 数据库数据量增长后可为 `sys_logininfor`、`sys_oper_log` 定期归档清理（系统「日志管理」或在 MySQL 中按时间删除）。

---

## 七、本机同构演练（未购买 ECS 时已完成）

在未购买 ECS 前，已在本机 Windows 用项目内置的 `E:\DevEnv\nginx\nginx.exe`（Nginx 1.30.5）按生产同构方式演练通过：

- 配置：`deploy/nginx/nginx.local.conf`（监听 **8088**，root 指向 `C:/Users/chuyang/lab-equip-deploy/web/dist`，`/prod-api/` 反向代理到 `127.0.0.1:8080`，开启 `gzip_static`、静态长缓存、SPA 回退、隐藏文件与敏感后缀拒绝）；
- 启动命令（Windows Nginx 对中文路径不兼容，故把配置复制到 ASCII 目录再启动）：

```powershell
# 1) 复制生产构建产物与配置到 ASCII 演练目录
robocopy "C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\ruoyi-vue3\dist" "C:\Users\chuyang\lab-equip-deploy\web\dist" /MIR
copy "C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\deploy\nginx\nginx.local.conf" "C:\Users\chuyang\lab-equip-deploy\conf\nginx.local.conf"
# 2) 校验配置并启动
cd /d E:\DevEnv\nginx
nginx.exe -t -p E:/DevEnv/nginx -c C:/Users/chuyang/lab-equip-deploy/conf/nginx.local.conf
start "" nginx.exe -p E:/DevEnv/nginx -c C:/Users/chuyang/lab-equip-deploy/conf/nginx.local.conf
```

演练验证结果（`GitHub仓库/scripts/prod_smoke.py`，结果文件 `prod_smoke_result.json`）：

| 验证项 | 结果 |
|---|---|
| 访问 `http://127.0.0.1:8088/` 与直接访问 `/lab/dashboard`（SPA 回退） | 200，未登录自动跳转 `/login?redirect=/lab/dashboard` |
| 管理员经 `/prod-api` 登录、看板 6 个图表渲染 | 通过 |
| 「导出台账」经 Nginx POST 代理下载 xlsx | 通过（6397 字节） |
| 刷新 `/lab/audit` 子路由不 404 且待审批数据加载 | 通过 |
| 学生 `student03` 登录看板个人面板 | 通过 |
| 静态 JS 响应头 | `Content-Encoding: gzip`、`Cache-Control: public, max-age=2592000, immutable` |
| `index.html` 响应头 | `Cache-Control: no-cache, no-store, must-revalidate` |
| 访问 `/.env` 等敏感路径 | 403 |
| 浏览器控制台报错 | 0 条 |

**本地演练合计 9/9 项通过**，说明 Nginx 配置、前端生产包与后端接口在生产同构环境下工作正常，上云时只需按第四章在 ECS 上执行同一套配置与脚本。

---

## 八、常见问题排查

| 现象 | 可能原因 | 处理方式 |
|---|---|---|
| 执行 `deploy_all.sh` 提示缺少依赖且不是 apt 系统 | 镜像为 Alibaba Cloud Linux / CentOS | 本手册按 Ubuntu 编写；如用其他发行版需手工 `dnf install java-21-openjdk mysql-server redis nginx` 并自行适配脚本 |
| 8080 端口未就绪 | 数据库密码、Redis、配置文件错误 | `journalctl -u lab-equip -n 80 --no-pager` 与 `/opt/lab-equip/logs/console.log` 查看报错；检查 `/opt/lab-equip/config/.env` 是否被改坏 |
| 页面打开 502 Bad Gateway | 后端未启动或崩溃 | `systemctl restart lab-equip`，看日志定位；确认 `ss -lnt` 有 `127.0.0.1:8080` |
| 页面 404 或刷新子路由 404 | Nginx 未加载 `try_files $uri $uri/ /index.html;` | 检查 `/etc/nginx/conf.d/lab-equip.conf` 是否被其他站点配置覆盖，`nginx -t && systemctl reload nginx` |
| 登录提示验证码失效 | 数据库中 `sys.account.captchaEnabled` 被改回 true | 执行 `update sys_config set config_value='false' where config_key='sys.account.captchaEnabled';` 后刷新（或按正常验证码登录） |
| 导出/接口 403 或 401 | 登录过期（默认 60 分钟）或 Token 密钥更换 | 重新登录；如更换了 `.env` 中 `LAB_TOKEN_SECRET`，执行 `redis-cli -n 0 FLUSHDB` 后重新登录 |
| 首页正常但接口 404 | Nginx `/prod-api/` 代理配置丢失尾部 `/` | 确认 `proxy_pass http://lab_equip_backend/;` 末尾有 `/`，重载 Nginx |
| 上传文件失败 | `/opt/lab-equip/uploadPath` 无写权限 | `chown -R labequip:labequip /opt/lab-equip/uploadPath` |
| 申请 HTTPS 证书失败 | 域名未解析到本机 / 80 被安全组拦截 / 域名未备案 | `ping <域名>` 验证解析；检查安全组 80；确认 ICP 备案与 certbot 日志 `/var/log/letsencrypt/letsencrypt.log` |
| `deploy_all.sh` 重跑后数据被重置 | 错误地加了 `--reimport` | 该参数会重新导入 SQL 覆盖业务数据，正常更新不要携带；通过备份恢复 |
| 忘记 admin 密码 | — | 可在 MySQL 中查看/重置加密串，或重新导入 `ry_20261117.sql`（会覆盖系统表），也可用其他管理员账号在后台重置 |
| 磁盘占满 | 日志或备份过多 | 检查 `/opt/lab-equip/logs`、`/var/log/nginx`、`/opt/lab-equip/backup/db`；日志 logback 保留 60 天，备份保留 14 天，可手工清理 |

---

## 九、可选：Docker Compose 方案（备选）

如果习惯容器化部署，`deploy/docker/` 提供了 `Dockerfile.backend`、`docker-compose.yml`、`nginx.docker.conf`、`.env.example`：

```bash
cd /opt/lab-equip/deploy/docker   # 需把整个 lab-equip 项目（含编译好的 jar 与 dist）上传到服务器
cp .env.example .env && vi .env   # 修改数据库密码、Redis 密码、Token 密钥
docker compose --env-file .env up -d --build
```

首次启动 MySQL 容器会自动执行 `ruoyi-vue/sql` 下 3 个 SQL 初始化数据。宿主机只需对公网开放 80（HTTPS 时可再映射 443），backend/mysql/redis 均在 compose 内网通信。该方案作为备选，**推荐优先使用第四章的 systemd + Nginx 方案**（资源占用更低、日志与系统服务统一管理）。

---

## 十、交付文件清单（deploy 目录）

| 文件 | 用途 |
|---|---|
| `deploy/README.md` | 部署目录总览与快速开始 |
| `deploy/阿里云ECS部署手册.md` | 本文档：购买、安全组、部署、HTTPS、运维、排障 |
| `deploy/config/application.yml` | 生产环境 Spring Boot 配置模板（环境变量注入） |
| `deploy/config/logback.xml` | 生产日志配置（路径 `/opt/lab-equip/logs`，60 天滚动） |
| `deploy/nginx/lab-equip.conf` | Linux Nginx 站点配置（gzip_static、静态缓存、/prod-api 反代、SPA、安全拒绝、HTTPS 示例） |
| `deploy/nginx/nginx.local.conf` | 本机 Windows 演练配置（8088 端口） |
| `deploy/systemd/lab-equip.service` | 后端 systemd 服务（开机自启、异常自动重启、优雅停机） |
| `deploy/scripts/deploy_all.sh` | Ubuntu 一键部署/更新脚本 |
| `deploy/scripts/backup_db.sh` | 数据库每日备份脚本（保留 14 天） |
| `deploy/scripts/make_release.ps1` | Windows 本地生成上云发布目录脚本 |
| `deploy/docker/*` | Docker Compose 备选方案 |