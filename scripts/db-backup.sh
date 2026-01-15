#!/bin/bash

# 資料庫備份腳本

set -e

# 顏色設定
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 取得專案目錄
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

# 載入環境變數
if [ -f ".env" ]; then
    source .env
else
    echo -e "${RED}錯誤: 找不到 .env 檔案${NC}"
    exit 1
fi

# 備份目錄
BACKUP_DIR="$PROJECT_ROOT/backups/database"
mkdir -p "$BACKUP_DIR"

# 時間戳記
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# 容器名稱
CONTAINER_NAME="${PROJECT}_mariadb"

echo -e "${BLUE}=== 資料庫備份工具 ===${NC}"
echo -e "容器: ${YELLOW}$CONTAINER_NAME${NC}"
echo -e "備份目錄: ${YELLOW}$BACKUP_DIR${NC}"
echo ""

# 檢查容器是否運行
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo -e "${RED}錯誤: 資料庫容器未運行${NC}"
    exit 1
fi

# 取得所有資料庫列表（排除系統資料庫）
echo -e "${YELLOW}取得資料庫列表...${NC}"
DATABASES=$(docker exec $CONTAINER_NAME mysql -u root -p${DB_ROOT_PASSWORD} -e "SHOW DATABASES;" | grep -Ev "^(Database|information_schema|performance_schema|mysql|sys)$")

if [ -z "$DATABASES" ]; then
    echo -e "${YELLOW}沒有找到需要備份的資料庫${NC}"
    exit 0
fi

echo -e "${GREEN}找到以下資料庫:${NC}"
echo "$DATABASES"
echo ""

# 備份每個資料庫
SUCCESS_COUNT=0
FAIL_COUNT=0

for DB in $DATABASES; do
    BACKUP_FILE="$BACKUP_DIR/${DB}_${TIMESTAMP}.sql"
    
    echo -e "${YELLOW}備份資料庫: $DB${NC}"
    
    if docker exec $CONTAINER_NAME mysqldump -u root -p${DB_ROOT_PASSWORD} \
        --single-transaction \
        --routines \
        --triggers \
        --events \
        "$DB" > "$BACKUP_FILE" 2>/dev/null; then
        
        # 壓縮備份檔案
        gzip "$BACKUP_FILE"
        BACKUP_FILE="${BACKUP_FILE}.gz"
        
        FILE_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        echo -e "${GREEN}✓ 備份成功: $BACKUP_FILE ($FILE_SIZE)${NC}"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        echo -e "${RED}✗ 備份失敗: $DB${NC}"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
    echo ""
done

# 顯示總結
echo -e "${BLUE}=== 備份總結 ===${NC}"
echo -e "${GREEN}成功: $SUCCESS_COUNT${NC}"
echo -e "${RED}失敗: $FAIL_COUNT${NC}"
echo -e "備份位置: ${YELLOW}$BACKUP_DIR${NC}"
echo ""

# 清理舊備份（保留最近 7 天）
echo -e "${YELLOW}清理超過 7 天的舊備份...${NC}"
find "$BACKUP_DIR" -name "*.sql.gz" -mtime +7 -delete
echo -e "${GREEN}✓ 清理完成${NC}"
