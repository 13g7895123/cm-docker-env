#!/bin/bash

# Docker Compose 專案啟動腳本
# 功能：偵測容器是否存在，若存在則先關閉再重新啟動

set -e

# 顏色設定
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 取得專案目錄
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

# 參數處理
BUILD_FLAG=""
if [ "$1" == "--build" ]; then
    BUILD_FLAG="--build"
fi

echo -e "${GREEN}=== Docker Compose 專案管理 ===${NC}"
echo "專案路徑: $PROJECT_ROOT"
echo ""

# 檢查 docker-compose.yml 是否存在
if [ ! -f "docker-compose.yml" ]; then
    echo -e "${RED}錯誤: 找不到 docker-compose.yml 檔案${NC}"
    exit 1
fi

# 檢查 .env 是否存在
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}警告: 找不到 .env 檔案${NC}"
    echo -e "${YELLOW}正在從 .env.example 複製...${NC}"
    if [ -f ".env.example" ]; then
        cp .env.example .env
        echo -e "${RED}請編輯 .env 檔案並設定正確的配置！${NC}"
        exit 1
    else
        echo -e "${RED}錯誤: 找不到 .env.example 檔案${NC}"
        exit 1
    fi
fi

# 檢查 Docker 是否運行
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}錯誤: Docker 未運行，請先啟動 Docker${NC}"
    exit 1
fi

# 檢查 Docker Compose 版本
if docker compose version > /dev/null 2>&1; then
    COMPOSE_CMD="docker compose"
elif docker-compose --version > /dev/null 2>&1; then
    COMPOSE_CMD="docker-compose"
else
    echo -e "${RED}錯誤: 找不到 Docker Compose，請先安裝${NC}"
    exit 1
fi
echo -e "${GREEN}使用命令: $COMPOSE_CMD${NC}"
echo ""

# 載入 .env 檔案
echo -e "${YELLOW}載入環境變數檔案 .env${NC}"
set -a
source .env
set +a

# 取得專案名稱
PROJECT_NAME=${PROJECT:-"cm-class"}

# 檢查容器是否存在
echo -e "${YELLOW}檢查容器狀態...${NC}"
CONTAINERS=$($COMPOSE_CMD ps -q 2>/dev/null || true)

if [ -n "$CONTAINERS" ]; then
    echo -e "${YELLOW}發現現有容器，準備停止並移除...${NC}"
    
    # 顯示現有容器
    $COMPOSE_CMD ps
    echo ""
    
    # 停止並移除容器
    echo -e "${YELLOW}停止容器...${NC}"
    $COMPOSE_CMD down
    
    echo -e "${GREEN}✓ 容器已停止並移除${NC}"
    echo ""
else
    echo -e "${GREEN}✓ 沒有發現現有容器${NC}"
    echo ""
fi

# 確認網路是否存在
NETWORK_NAME=${NETWORK_NAME:-"cm-class-network"}
if ! docker network inspect "$NETWORK_NAME" > /dev/null 2>&1; then
    echo -e "${YELLOW}建立外部網路: $NETWORK_NAME${NC}"
    docker network create "$NETWORK_NAME"
    echo -e "${GREEN}✓ 網路已建立${NC}"
    echo ""
fi

# 創建必要的目錄
echo -e "${YELLOW}創建必要的目錄...${NC}"
mkdir -p docker/mariadb/data docker/mariadb/logs docker/mariadb/initdb.d
echo -e "${GREEN}✓ 目錄已創建${NC}"
echo ""

# 啟動容器
if [ -n "$BUILD_FLAG" ]; then
    echo -e "${GREEN}重新建置並啟動 Docker Compose 專案...${NC}"
    $COMPOSE_CMD up -d --build
else
    echo -e "${GREEN}啟動 Docker Compose 專案...${NC}"
    $COMPOSE_CMD up -d
fi

# 等待容器啟動
echo ""
echo -e "${YELLOW}等待容器啟動...${NC}"
sleep 5

# 等待健康檢查
echo -e "${YELLOW}等待服務健康檢查...${NC}"
max_wait=60
waited=0
while [ $waited -lt $max_wait ]; do
    if docker compose ps | grep -q "healthy"; then
        echo -e "${GREEN}✓ 服務健康檢查通過${NC}"
        break
    fi
    echo -n "."
    sleep 2
    waited=$((waited + 2))
done
echo ""

# 顯示容器狀態
echo ""
echo -e "${GREEN}=== 容器狀態 ===${NC}"
$COMPOSE_CMD ps

# 顯示服務資訊
echo ""
echo -e "${GREEN}=== 服務資訊 ===${NC}"
if [ -n "${NGINX_PORT}" ]; then
    echo -e "Nginx:      ${GREEN}http://localhost:${NGINX_PORT}${NC}"
fi
if [ -n "${BACKEND_PORT}" ]; then
    echo -e "Backend:    ${GREEN}http://localhost:${BACKEND_PORT}${NC}"
fi
if [ -n "${PMA_PORT}" ]; then
    echo -e "phpMyAdmin: ${GREEN}http://localhost:${PMA_PORT}${NC}"
    echo -e "            用戶: ${DB_USER}"
fi
if [ -n "${DB_PORT}" ]; then
    echo -e "MariaDB:    ${GREEN}localhost:${DB_PORT}${NC}"
    echo -e "            用戶: root / ${DB_USER}"
fi

echo ""
echo -e "${GREEN}✓ 專案啟動完成！${NC}"
echo ""
echo -e "常用命令："
echo -e "  查看日誌: ${YELLOW}make logs${NC} 或 ${YELLOW}$COMPOSE_CMD logs -f${NC}"
echo -e "  停止服務: ${YELLOW}make stop${NC} 或 ${YELLOW}$COMPOSE_CMD down${NC}"
echo -e "  重啟服務: ${YELLOW}make restart${NC}"
echo -e "  進入容器: ${YELLOW}make shell${NC}"
