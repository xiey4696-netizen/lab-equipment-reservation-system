#!/usr/bin/env bash
# =====================================================================
# 实验室设备预约与借用管理系统 —— 阿里云 ECS 一键部署脚本
# 适用系统：Ubuntu 22.04 / 24.04 LTS（阿里云 ECS）
# 执行方式：sudo bash /tmp/lab-equip-release/scripts/deploy_all.sh [域名或公网IP] [--reimport]
#   - 第一次执行会：安装依赖（如缺失）→ 建目录 → 建库导入 SQL → 生成 .env
#     → 安装 systemd 服务 → 配置 Nginx → 启动并自检
#   - 再次执行只更新 jar / 前端 dist / 配置并重启，不会覆盖数据库
#   - 加 --reimport 参数会重新导入 SQL（会覆盖业务表数据，谨慎使用）
# =====================================================================
set -euo pipefail

RELEASE_DIR="${RELEASE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
APP_DIR="/opt/lab-equip"
DOMAIN="${1:-${DOMAIN:-_}}"
REIMPORT="${2:-}"

if [ "$(id -u)" -ne 0 ]; then
  echo "[错误] 请使用 root 或 sudo 执行本脚本：sudo bash $0 [域名或公网IP]"
  exit 1
fi

echo "==================== 1/8 检查运行依赖 ===================="
if ! command -v java >/dev/null 2>&1 || ! command -v mysql >/dev/null 2>&1 || ! command -v nginx >/dev/null 2>&1 || ! command -v redis-server >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    echo "[信息] 检测到缺少依赖，开始通过 apt 安装（JDK21、MySQL8、Redis、Nginx）..."
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y openjdk-21-jre-headless mysql-server redis-server nginx curl openssl
  else
    echo "[错误] 当前系统不是 apt 系发行版，请先手工安装：JDK 21、MySQL 8、Redis、Nginx、curl、openssl"
    exit 1
  fi
fi
java -version 2>&1 | head -n 1
mysql --version
nginx -v 2>&1
redis-server --version | head -n 1

for f in "app/ruoyi-admin.jar" "web/dist.tar.gz" "config/application.yml" "config/logback.xml" \
         "sql/ry_20261117.sql" "sql/quartz.sql" "sql/lab_equip_business.sql" \
         "nginx/lab-equip.conf" "systemd/lab-equip.service"; do
  if [ ! -f "$RELEASE_DIR/$f" ]; then
    echo "[错误] 发布目录缺少文件：$RELEASE_DIR/$f"
    echo "       请先在本地项目根目录执行 deploy/scripts/make_release.ps1 生成完整的发布目录"
    exit 1
  fi
done

echo "==================== 2/8 创建运行用户与目录 ===================="
id -u labequip >/dev/null 2>&1 || useradd --system --home-dir "$APP_DIR" --shell /usr/sbin/nologin labequip
mkdir -p "$APP_DIR"/{app,web,config,logs,uploadPath,backup/db,scripts}
systemctl stop lab-equip.service >/dev/null 2>&1 || true

echo "==================== 3/8 部署后端 jar 与前端静态资源 ===================="
install -m 644 "$RELEASE_DIR/app/ruoyi-admin.jar" "$APP_DIR/app/ruoyi-admin.jar"
rm -rf "$APP_DIR/web/dist"
mkdir -p "$APP_DIR/web/dist"
tar -xzf "$RELEASE_DIR/web/dist.tar.gz" -C "$APP_DIR/web/dist"
install -m 640 "$RELEASE_DIR/config/application.yml" "$APP_DIR/config/application.yml"
install -m 640 "$RELEASE_DIR/config/logback.xml" "$APP_DIR/config/logback.xml"
install -m 755 "$RELEASE_DIR/scripts/backup_db.sh" "$APP_DIR/scripts/backup_db.sh"
install -m 644 "$RELEASE_DIR/systemd/lab-equip.service" /etc/systemd/system/lab-equip.service
chown -R labequip:labequip "$APP_DIR"

echo "==================== 4/8 生成生产环境变量文件 .env ===================="
ENV_FILE="$APP_DIR/config/.env"
if [ ! -f "$ENV_FILE" ]; then
  DB_PASS="${DB_PASSWORD:-LabEquip@$(openssl rand -hex 6)}"
  TOKEN_SECRET="${TOKEN_SECRET:-$(openssl rand -hex 32)}"
  cat > "$ENV_FILE" <<EOF
# 数据库连接（账号 lab_equip 由本脚本自动创建）
# 注意：值外层加单引号，避免密码中的 @ / # / & 等字符被 shell 误解析
LAB_DB_USERNAME='lab_equip'
LAB_DB_PASSWORD='${DB_PASS}'
LAB_DB_URL='jdbc:mysql://127.0.0.1:3306/lab_equip?useUnicode=true&characterEncoding=utf8&zeroDateTimeBehavior=convertToNull&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai'
# Redis
LAB_REDIS_HOST='127.0.0.1'
LAB_REDIS_PORT='6379'
LAB_REDIS_PASSWORD=''
# 登录令牌：64 位随机密钥，过期时间（分钟）
LAB_TOKEN_SECRET='${TOKEN_SECRET}'
LAB_TOKEN_EXPIRE='60'
# 文件上传根目录
LAB_UPLOAD_PATH='${APP_DIR}/uploadPath'
EOF
  chmod 600 "$ENV_FILE"
  echo "[信息] 已生成 $ENV_FILE（数据库密码与 Token 密钥均随机生成，请妥善保存）"
else
  echo "[信息] 检测到已有 $ENV_FILE，沿用现有配置"
fi
set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a
if [ -z "${LAB_DB_PASSWORD:-}" ]; then
  echo "[错误] $ENV_FILE 中缺少 LAB_DB_PASSWORD"
  exit 1
fi

echo "==================== 5/8 初始化数据库并导入基线 SQL ===================="
systemctl enable --now mysql >/dev/null 2>&1 || systemctl enable --now mysqld >/dev/null 2>&1 || true
systemctl enable --now redis-server >/dev/null 2>&1 || systemctl enable --now redis >/dev/null 2>&1 || true

mysql -uroot <<SQL
CREATE DATABASE IF NOT EXISTS lab_equip DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS 'lab_equip'@'localhost' IDENTIFIED BY '${LAB_DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'lab_equip'@'127.0.0.1' IDENTIFIED BY '${LAB_DB_PASSWORD}';
ALTER USER 'lab_equip'@'localhost' IDENTIFIED BY '${LAB_DB_PASSWORD}';
ALTER USER 'lab_equip'@'127.0.0.1' IDENTIFIED BY '${LAB_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON lab_equip.* TO 'lab_equip'@'localhost';
GRANT ALL PRIVILEGES ON lab_equip.* TO 'lab_equip'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

SYS_USER_EXISTS=$(mysql -uroot -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='lab_equip' AND table_name='sys_user';")
if [ "$SYS_USER_EXISTS" = "0" ] || [ "$REIMPORT" = "--reimport" ]; then
  echo "[信息] 正在导入 RuoYi 基础库、定时任务表与实验室业务基线数据 ..."
  mysql -uroot --default-character-set=utf8mb4 lab_equip < "$RELEASE_DIR/sql/ry_20261117.sql"
  mysql -uroot --default-character-set=utf8mb4 lab_equip < "$RELEASE_DIR/sql/quartz.sql"
  mysql -uroot --default-character-set=utf8mb4 lab_equip < "$RELEASE_DIR/sql/lab_equip_business.sql"
  echo "[信息] SQL 导入完成（已内置关闭登录验证码、30 台设备、6 间实验室、7 个演示账号）"
else
  echo "[信息] 数据库已存在业务表，跳过导入（如需重置请追加 --reimport 参数）"
fi
# 升级发布时清理旧会话缓存，避免旧 Token 干扰
redis-cli -n 0 FLUSHDB >/dev/null 2>&1 || true

echo "==================== 6/8 启动后端 systemd 服务 ===================="
chown -R labequip:labequip "$APP_DIR"
systemctl daemon-reload
systemctl enable lab-equip.service >/dev/null 2>&1 || true
systemctl restart lab-equip.service
BACKEND_OK=0
for i in $(seq 1 45); do
  if ss -lnt 2>/dev/null | grep -q ':8080 '; then BACKEND_OK=1; break; fi
  sleep 2
done
if [ "$BACKEND_OK" != "1" ]; then
  echo "[错误] 后端 8080 端口未在 90 秒内就绪，最近日志如下："
  journalctl -u lab-equip.service -n 40 --no-pager || true
  tail -n 40 "$APP_DIR/logs/console.log" 2>/dev/null || true
  exit 1
fi
echo "[信息] 后端已就绪：127.0.0.1:8080"

echo "==================== 7/8 配置 Nginx 并设置每日备份 ===================="
sed "s/server_name lab.example.com;/server_name ${DOMAIN};/" "$RELEASE_DIR/nginx/lab-equip.conf" > /etc/nginx/conf.d/lab-equip.conf
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx >/dev/null 2>&1 || true
systemctl reload nginx 2>/dev/null || systemctl restart nginx
if command -v getenforce >/dev/null 2>&1 && [ "$(getenforce 2>/dev/null || true)" = "Enforcing" ]; then
  setsebool -P httpd_can_network_connect 1 >/dev/null 2>&1 || true
fi
cat > /etc/cron.d/lab-equip-backup <<'CRON'
# 每天凌晨 2 点自动备份 lab_equip 数据库，保留 14 天
0 2 * * * root /opt/lab-equip/scripts/backup_db.sh >> /opt/lab-equip/logs/backup.log 2>&1
CRON
chmod 644 /etc/cron.d/lab-equip-backup

echo "==================== 8/8 部署自检 ===================="
echo -n "[检查] 后端接口经 Nginx 代理访问 /prod-api/captchaImage 状态码："
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1/prod-api/captchaImage || true
echo -n "[检查] 前端首页 http://127.0.0.1/ 状态码："
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: lab.local' http://127.0.0.1/ || true

echo ""
echo "==================== 部署完成 ===================="
echo "访问地址（域名/IP 生效后）： http://${DOMAIN}"
echo "演示账号（密码均为 admin123，上线后请立即修改）："
echo "  超级管理员 admin        设备管理员 labadmin / teacher01"
echo "  学生       student01 ~ student05"
echo "常用运维命令："
echo "  查看后端状态： systemctl status lab-equip --no-pager"
echo "  查看后端日志： tail -f /opt/lab-equip/logs/console.log"
echo "  重启后端：     systemctl restart lab-equip"
echo "  手工备份库：   /opt/lab-equip/scripts/backup_db.sh"
echo "  配置 HTTPS：   apt install -y certbot python3-certbot-nginx && certbot --nginx -d 你的域名"
echo "注意：请在阿里云安全组中只放行 22 / 80 / 443 端口，8080 和 3306 不要对公网开放。"