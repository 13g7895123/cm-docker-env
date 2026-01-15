#!/bin/bash

# Docker Compose 專案重啟腳本

set -e

# 顏色設定
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 取得腳本目錄
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${YELLOW}=== 重新啟動 Docker Compose 專案 ===${NC}"
echo ""

# 停止服務
echo -e "${YELLOW}步驟 1/2: 停止服務${NC}"
"$SCRIPT_DIR/stop.sh"

echo ""
echo -e "${YELLOW}步驟 2/2: 啟動服務${NC}"
"$SCRIPT_DIR/start.sh"

echo ""
echo -e "${GREEN}✓ 重啟完成！${NC}"
