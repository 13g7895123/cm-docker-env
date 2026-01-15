#!/bin/bash

# 資料庫匯入腳本（簡化版，具體邏輯需要根據您的需求調整）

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

echo -e "${BLUE}=== 資料庫匯入工具 ===${NC}"
echo ""
echo -e "${YELLOW}注意: 此為簡化版腳本${NC}"
echo -e "${YELLOW}請根據您的需求編輯此檔案或使用 database/ 目錄下的專用腳本${NC}"
echo ""

# 載入環境變數
if [ -f ".env" ]; then
    source .env
else
    echo -e "${RED}錯誤: 找不到 .env 檔案${NC}"
    exit 1
fi

CONTAINER_NAME="${PROJECT}_mariadb"

# 檢查容器是否運行
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo -e "${RED}錯誤: 資料庫容器未運行${NC}"
    echo -e "${YELLOW}請先執行: make start${NC}"
    exit 1
fi

echo -e "${GREEN}資料庫容器運行正常${NC}"
echo ""
echo -e "請選擇匯入方式:"
echo -e "  1. 使用 database/import_databases.sh (批量匯入)"
echo -e "  2. 使用 database/exception/import_specific.sh (指定匯入)"
echo -e "  3. 手動匯入單一檔案"
echo ""

read -p "請選擇 (1-3): " choice

case $choice in
    1)
        if [ -f "database/import_databases.sh" ]; then
            ./database/import_databases.sh
        else
            echo -e "${RED}找不到 database/import_databases.sh${NC}"
        fi
        ;;
    2)
        if [ -f "database/exception/import_specific.sh" ]; then
            ./database/exception/import_specific.sh
        else
            echo -e "${RED}找不到 database/exception/import_specific.sh${NC}"
        fi
        ;;
    3)
        read -p "請輸入 SQL 檔案路徑: " sql_file
        if [ -f "$sql_file" ]; then
            read -p "請輸入目標資料庫名稱: " db_name
            echo -e "${YELLOW}匯入中...${NC}"
            docker exec -i $CONTAINER_NAME mysql -u root -p${DB_ROOT_PASSWORD} "$db_name" < "$sql_file"
            echo -e "${GREEN}✓ 匯入完成${NC}"
        else
            echo -e "${RED}檔案不存在: $sql_file${NC}"
        fi
        ;;
    *)
        echo -e "${RED}無效的選擇${NC}"
        exit 1
        ;;
esac
