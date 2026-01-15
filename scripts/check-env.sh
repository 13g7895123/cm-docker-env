#!/bin/bash

# 環境檢查腳本

# 顏色設定
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 取得專案目錄
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}=== 環境配置檢查 ===${NC}"
echo ""

# 檢查項目計數
PASS=0
FAIL=0
WARN=0

check_pass() {
    echo -e "${GREEN}✓${NC} $1"
    PASS=$((PASS + 1))
}

check_fail() {
    echo -e "${RED}✗${NC} $1"
    FAIL=$((FAIL + 1))
}

check_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
    WARN=$((WARN + 1))
}

# 檢查 Docker
echo -e "${YELLOW}檢查 Docker...${NC}"
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    check_pass "Docker 已安裝: $DOCKER_VERSION"
    
    if docker info > /dev/null 2>&1; then
        check_pass "Docker 服務運行中"
    else
        check_fail "Docker 服務未運行"
    fi
else
    check_fail "Docker 未安裝"
fi

# 檢查 Docker Compose
echo ""
echo -e "${YELLOW}檢查 Docker Compose...${NC}"
if docker compose version > /dev/null 2>&1; then
    COMPOSE_VERSION=$(docker compose version)
    check_pass "Docker Compose 已安裝: $COMPOSE_VERSION"
elif docker-compose --version > /dev/null 2>&1; then
    COMPOSE_VERSION=$(docker-compose --version)
    check_pass "Docker Compose 已安裝: $COMPOSE_VERSION"
else
    check_fail "Docker Compose 未安裝"
fi

# 檢查必要文件
echo ""
echo -e "${YELLOW}檢查專案文件...${NC}"
cd "$PROJECT_ROOT"

if [ -f "docker-compose.yml" ]; then
    check_pass "docker-compose.yml 存在"
else
    check_fail "docker-compose.yml 不存在"
fi

if [ -f ".env" ]; then
    check_pass ".env 存在"
    
    # 檢查必要的環境變數
    source .env
    
    required_vars=("PROJECT" "PROJECT_PATH" "NGINX_PORT" "DB_PORT" "DB_ROOT_PASSWORD")
    for var in "${required_vars[@]}"; do
        if [ -n "${!var}" ]; then
            check_pass "環境變數 $var 已設定"
        else
            check_fail "環境變數 $var 未設定"
        fi
    done
    
    # 檢查 PROJECT_PATH 是否存在
    if [ -d "$PROJECT_PATH" ]; then
        check_pass "專案路徑存在: $PROJECT_PATH"
    else
        check_fail "專案路徑不存在: $PROJECT_PATH"
    fi
else
    check_fail ".env 不存在"
    if [ -f ".env.example" ]; then
        check_warn "請從 .env.example 複製並編輯 .env"
    fi
fi

if [ -f "Dockerfile" ]; then
    check_pass "Dockerfile 存在"
else
    check_fail "Dockerfile 不存在"
fi

# 檢查目錄結構
echo ""
echo -e "${YELLOW}檢查目錄結構...${NC}"
required_dirs=("docker" "docker/nginx/conf.d" "docker/php/conf.d" "docker/mariadb/conf.d" "scripts")
for dir in "${required_dirs[@]}"; do
    if [ -d "$dir" ]; then
        check_pass "目錄存在: $dir"
    else
        check_warn "目錄不存在: $dir"
    fi
done

# 檢查端口占用
echo ""
echo -e "${YELLOW}檢查端口占用...${NC}"
if [ -f ".env" ]; then
    source .env
    ports=("$NGINX_PORT" "$BACKEND_PORT" "$DB_PORT" "$PMA_PORT")
    port_names=("NGINX" "BACKEND" "DATABASE" "PHPMYADMIN")
    
    for i in "${!ports[@]}"; do
        port="${ports[$i]}"
        name="${port_names[$i]}"
        if lsof -i ":$port" > /dev/null 2>&1; then
            check_warn "端口 $port ($name) 已被占用"
        else
            check_pass "端口 $port ($name) 可用"
        fi
    done
fi

# 檢查 Docker 網路
echo ""
echo -e "${YELLOW}檢查 Docker 網路...${NC}"
if [ -f ".env" ]; then
    source .env
    NETWORK_NAME=${NETWORK_NAME:-"cm-class-network"}
    if docker network inspect "$NETWORK_NAME" > /dev/null 2>&1; then
        check_pass "Docker 網路存在: $NETWORK_NAME"
    else
        check_warn "Docker 網路不存在: $NETWORK_NAME (啟動時會自動創建)"
    fi
fi

# 總結
echo ""
echo -e "${BLUE}=== 檢查總結 ===${NC}"
echo -e "${GREEN}通過: $PASS${NC}"
echo -e "${YELLOW}警告: $WARN${NC}"
echo -e "${RED}失敗: $FAIL${NC}"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✓ 環境配置正常，可以啟動專案！${NC}"
    echo -e "執行: ${YELLOW}make start${NC} 或 ${YELLOW}./scripts/start.sh${NC}"
    exit 0
else
    echo -e "${RED}✗ 發現問題，請先修復後再啟動專案${NC}"
    exit 1
fi
