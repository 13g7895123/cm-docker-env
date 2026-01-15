#!/bin/bash

# 資料庫還原腳本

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

echo -e "${BLUE}=== 資料庫還原工具 ===${NC}"
echo ""

# 檢查備份目錄
if [ ! -d "$BACKUP_DIR" ]; then
    echo -e "${RED}錯誤: 備份目錄不存在: $BACKUP_DIR${NC}"
    exit 1
fi

# 列出可用的備份檔案
echo -e "${YELLOW}可用的備份檔案:${NC}"
BACKUPS=($(find "$BACKUP_DIR" -name "*.sql.gz" -type f | sort -r))

if [ ${#BACKUPS[@]} -eq 0 ]; then
    echo -e "${RED}沒有找到備份檔案${NC}"
    exit 1
fi

# 顯示備份列表
for i in "${!BACKUPS[@]}"; do
    FILE="${BACKUPS[$i]}"
    FILENAME=$(basename "$FILE")
    FILESIZE=$(du -h "$FILE" | cut -f1)
    FILEDATE=$(stat -c %y "$FILE" | cut -d' ' -f1,2 | cut -d'.' -f1)
    echo -e "  $((i+1)). ${GREEN}$FILENAME${NC} ($FILESIZE) - $FILEDATE"
done

echo ""
read -p "請選擇要還原的備份檔案編號 (1-${#BACKUPS[@]}): " choice

# 驗證輸入
if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#BACKUPS[@]}" ]; then
    echo -e "${RED}無效的選擇${NC}"
    exit 1
fi

SELECTED_BACKUP="${BACKUPS[$((choice-1))]}"
FILENAME=$(basename "$SELECTED_BACKUP")

# 從檔名提取資料庫名稱
DB_NAME=$(echo "$FILENAME" | sed 's/_[0-9]\{8\}_[0-9]\{6\}\.sql\.gz$//')

echo ""
echo -e "${YELLOW}選擇的備份: $FILENAME${NC}"
echo -e "${YELLOW}目標資料庫: $DB_NAME${NC}"
echo ""
echo -e "${RED}警告: 這將覆蓋資料庫 '$DB_NAME' 的所有資料！${NC}"
read -p "確定要繼續嗎? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo -e "${YELLOW}已取消還原${NC}"
    exit 0
fi

# 容器名稱
CONTAINER_NAME="${PROJECT}_mariadb"

# 檢查容器是否運行
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo -e "${RED}錯誤: 資料庫容器未運行${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}還原中...${NC}"

# 解壓縮並匯入
gunzip -c "$SELECTED_BACKUP" | docker exec -i $CONTAINER_NAME mysql -u root -p${DB_ROOT_PASSWORD} "$DB_NAME"

echo ""
echo -e "${GREEN}✓ 資料庫還原完成${NC}"
