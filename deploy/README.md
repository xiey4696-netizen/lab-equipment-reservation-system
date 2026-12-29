# 部署与上云目录说明（deploy）

本目录提供《实验室设备预约与借用管理系统》的生产化部署配置、一键脚本与阿里云 ECS 上云手册。已在**本机 Windows + Nginx 8088 端口**完成生产同构演练（9/9 项通过），并已部署到**阿里云中国香港 ECS（8.217.41.14）**，通过 Cloudflare HTTPS 与备用 sslip 地址验收；重新部署可按本目录手册执行。

## 目录结构

```
deploy/
├─ README.md                     # 本文件
├─ 阿里云ECS部署手册.md           # 购买选型、安全组、部署、HTTPS、运维、排障（完整教程）
├─ config/
│  ├─ application.yml            # 生产配置模板（环境变量注入数据库密码 / Redis / Token 密钥）
│  └─ logback.xml                # 生产日志配置（/opt/lab-equip/logs，60 天滚动）
├─ nginx/
│  ├─ lab-equip.conf             # Linux 生产 Nginx 配置（gzip + gzip_static + 静态缓存 + /prod-api 反代 + SPA 回退 + 安全拒绝）
│  └─ nginx.local.conf           # Windows 本机演练配置（监听 8088）
├─ systemd/
│  └─ lab-equip.service          # 后端开机自启服务（labequip 用户，127.0.0.1:8080）
├─ scripts/
│  ├─ deploy_all.sh              # Ubuntu 一键部署 / 更新脚本
│  ├─ backup_db.sh               # 数据库每日备份（mysqldump + gzip，保留 14 天）
│  └─ make_release.ps1           # Windows 本地生成上云发布目录 release/
└─ docker/                       # 备选 Docker Compose 方案
   ├─ Dockerfile.backend
   ├─ docker-compose.yml
   ├─ nginx.docker.conf
   └─ .env.example
```

## 快速开始（购买 ECS 后三步上线）

1. **本地生成发布目录**（在 `lab-equip` 根目录执行）：

   ```powershell
   powershell -ExecutionPolicy Bypass -File deploy\scripts\make_release.ps1 -Build
   ```

2. **上传到 ECS**：

   ```powershell
   scp -r C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\release root@<ECS公网IP>:/tmp/lab-equip-release
   ```

3. **登录 ECS 一键部署**：

   ```bash
   ssh root@<ECS公网IP>
   sudo bash /tmp/lab-equip-release/scripts/deploy_all.sh _        # 用 IP 访问
   # 或： sudo bash /tmp/lab-equip-release/scripts/deploy_all.sh lab.example.com   # 用已备案域名访问
   ```

部署完成后访问 `http://<ECS公网IP>`，使用 `admin / admin123` 登录（上线后请立即修改演示账号密码）。详细步骤、HTTPS 证书、备份恢复、更新回滚与排障见《阿里云ECS部署手册.md》。

## 本机生产同构演练（已完成）

```powershell
# 1) 复制生产构建产物与 Nginx 配置到 ASCII 路径（Windows 版 Nginx 不支持中文路径）
robocopy "C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\ruoyi-vue3\dist" "C:\Users\chuyang\lab-equip-deploy\web\dist" /MIR
copy "C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\deploy\nginx\nginx.local.conf" "C:\Users\chuyang\lab-equip-deploy\conf\nginx.local.conf"
# 2) 启动（后端 8080 已运行时）
cd /d E:\DevEnv\nginx
start "" nginx.exe -p E:/DevEnv/nginx -c C:/Users/chuyang/lab-equip-deploy/conf/nginx.local.conf
# 3) 自动化验证（9/9 通过）
python C:\Users\chuyang\Desktop\学习\实训项目\GitHub仓库\scripts\prod_smoke.py
```

已验证：SPA 路由回退、`/prod-api` 反向代理登录与导出下载、静态资源 `gzip` 与 30 天缓存、`index.html` 不缓存、`/.env` 访问 403、管理端/学生端看板与 6 图表、浏览器零报错。结果文件：`GitHub仓库/scripts/prod_smoke_result.json`。

## 安全要点

- 后端 `server.address=127.0.0.1`，只允许本机 Nginx 访问；
- 生产配置中 Druid 监控页与 Swagger 全部关闭；
- 数据库、Redis、Token 密钥通过 `/opt/lab-equip/config/.env`（权限 600）注入，不写死在代码；
- 安全组仅开放 22 / 80 / 443，**不要**放行 8080 / 3306 / 6379；
- Nginx 禁止访问隐藏文件及 `.sql/.bak/.log/.env` 后缀；
- 首次上线后立即修改演示账号密码。