#!/bin/bash

# Docker Compose 專案停止腳本

set -e

# 顏色設定
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 取得專案目錄
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

echo -e "${YELLOW}=== 停止 Docker Compose 專案 ===${NC}"
echo "專案路徑: $PROJECT_ROOT"
echo ""

# 檢查 Docker Compose 版本
if docker compose version > /dev/null 2>&1; then
    COMPOSE_CMD="docker compose"
elif docker-compose --version > /dev/null 2>&1; then
    COMPOSE_CMD="docker-compose"
else
    echo -e "${RED}錯誤: 找不到 Docker Compose${NC}"
    exit 1
fi

# 顯示當前容器狀態
echo -e "${YELLOW}當前容器狀態:${NC}"
$COMPOSE_CMD ps

echo ""
echo -e "${YELLOW}正在停止容器...${NC}"
$COMPOSE_CMD down

echo ""
echo -e "${GREEN}✓ 所有容器已停止並移除${NC}"
