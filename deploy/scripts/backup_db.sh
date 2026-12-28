#!/usr/bin/env bash
# =====================================================================
# 实验室设备预约与借用管理系统 —— 数据库自动备份脚本
# 功能：mysqldump 全量备份 lab_equip 并 gzip 压缩，自动清理超过保留天数的旧备份
# 用法：/opt/lab-equip/scripts/backup_db.sh
# 定时：deploy_all.sh 会写入 /etc/cron.d/lab-equip-backup，每天 02:00 执行
# 恢复：gunzip -c /opt/lab-equip/backup/db/lab_equip_YYYYMMDD_HHMMSS.sql.gz | mysql -uroot lab_equip
# =====================================================================
set -euo pipefail

ENV_FILE="/opt/lab-equip/config/.env"
if [ -f "$ENV_FILE" ]; then
  set -a
  # shellcheck disable=SC1090
  . "$ENV_FILE"
  set +a
fi

BACKUP_DIR="${LAB_BACKUP_DIR:-/opt/lab-equip/backup/db}"
KEEP_DAYS="${LAB_BACKUP_KEEP_DAYS:-14}"
DB_NAME="${LAB_DB_NAME:-lab_equip}"
DB_HOST="${LAB_DB_HOST:-127.0.0.1}"
DB_PORT="${LAB_DB_PORT:-3306}"
DB_USER="${LAB_DB_USERNAME:-lab_equip}"
DB_PASS="${LAB_DB_PASSWORD:-}"

if [ -z "$DB_PASS" ]; then
  echo "[错误] 未读取到 LAB_DB_PASSWORD，请检查 $ENV_FILE" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
STAMP=$(date +%Y%m%d_%H%M%S)
FILE="$BACKUP_DIR/${DB_NAME}_${STAMP}.sql.gz"

mysqldump -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" \
  --single-transaction --routines --triggers --default-character-set=utf8mb4 \
  "$DB_NAME" | gzip -9 > "$FILE"
chmod 600 "$FILE"

# 清理过期备份
find "$BACKUP_DIR" -name "${DB_NAME}_*.sql.gz" -type f -mtime +"$KEEP_DAYS" -delete

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 备份成功 -> $FILE ($(du -h "$FILE" | cut -f1))"