# 設置指南

本文檔提供詳細的專案設置步驟。

## 📋 前置需求

### 1. 安裝 Docker

#### Linux (Ubuntu/Debian)
```bash
# 更新套件
sudo apt-get update

# 安裝依賴
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# 添加 Docker GPG key
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# 設置 repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 安裝 Docker Engine
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 將當前用戶加入 docker 群組
sudo usermod -aG docker $USER

# 重新登入以套用群組變更
```

#### Windows/Mac
下載並安裝 Docker Desktop：
- Windows: https://docs.docker.com/desktop/install/windows-install/
- Mac: https://docs.docker.com/desktop/install/mac-install/

### 2. 驗證安裝

```bash
docker --version
docker compose version
```

## 🔧 專案設置

### 步驟 1: 準備專案目錄

```bash
# 進入專案目錄
cd /home/jarvis/project/job/rebuild_cm/2511031800_optimized

# 確認目錄結構
ls -la
```

### 步驟 2: 配置環境變數

```bash
# 複製環境變數範例
cp .env.example .env

# 編輯環境變數
nano .env  # 或使用 vim, code 等編輯器
```

**必須修改的設定：**

```ini
# 1. 設定專案路徑（指向您的 PHP 程式碼）
PROJECT_PATH=/path/to/your/php/project

# 2. 設定資料庫密碼（請使用強密碼）
DB_ROOT_PASSWORD=your_strong_password_here
DB_PASSWORD=your_app_password_here

# 3. 如有端口衝突，可修改端口
NGINX_PORT=9191
BACKEND_PORT=9291
DB_PORT=9391
PMA_PORT=9491
```

### 步驟 3: 從舊專案複製資料庫配置（可選）

如果您有舊專案的資料庫腳本，請複製：

```bash
# 複製資料庫匯入腳本
cp -r /path/to/old/project/database ./

# 複製主配置檔案
cp /path/to/old/project/main_cfg.php ./
cp /path/to/old/project/main_db_cfg.php ./
```

### 步驟 4: 創建必要的目錄

```bash
# 創建資料目錄（Docker 會自動使用）
mkdir -p docker/mariadb/data
mkdir -p docker/mariadb/logs
mkdir -p docker/mariadb/initdb.d
mkdir -p backups/database

# 創建日誌 .gitkeep
touch docker/mariadb/data/.gitkeep
touch docker/mariadb/logs/.gitkeep
```

### 步驟 5: 檢查環境

```bash
# 執行環境檢查
make check

# 或直接執行腳本
./scripts/check-env.sh
```

### 步驟 6: 啟動服務

```bash
# 首次啟動（會下載映像並建置）
make start

# 或使用腳本
./scripts/start.sh
```

### 步驟 7: 驗證服務

```bash
# 查看容器狀態
make ps

# 查看日誌
make logs

# 測試訪問
curl http://localhost:9191
```

## 🗃️ 資料庫設置

### 方式 1: 使用現有的匯入腳本

如果您有 `database/` 目錄：

```bash
# 執行資料庫匯入
./database/import_databases.sh

# 或使用特定匯入
./database/exception/import_specific.sh
```

### 方式 2: 手動匯入

```bash
# 進入資料庫容器
make shell-db

# 在容器內執行
mysql -u root -p

# 輸入密碼後創建資料庫並匯入
```

### 方式 3: 使用 phpMyAdmin

1. 訪問 http://localhost:9491
2. 使用 `.env` 中設定的帳密登入
3. 通過界面匯入 SQL 檔案

## 🔍 故障排除

### Docker 網路問題

```bash
# 手動創建網路
docker network create cm-class-network

# 重新啟動
make restart
```

### 端口衝突

```bash
# 查看端口占用
sudo lsof -i :9191
sudo lsof -i :9291
sudo lsof -i :9391
sudo lsof -i :9491

# 修改 .env 中的端口設定
```

### 權限問題

```bash
# PHP 專案目錄權限
chmod -R 755 /path/to/your/project

# writable 目錄權限
docker compose exec app chmod -R 777 /var/www/html/ci4/writable
```

### 資料庫連接失敗

1. 確認容器運行：`docker compose ps`
2. 查看資料庫日誌：`make logs-db`
3. 確認密碼設定正確
4. 確認應用配置使用主機名 `db` 而非 `localhost`

## 📊 效能調整

### MariaDB 記憶體設定

根據您的系統記憶體調整 `docker/mariadb/conf.d/my.cnf`：

```ini
# 4GB RAM 系統
innodb_buffer_pool_size = 1G

# 8GB RAM 系統
innodb_buffer_pool_size = 2G

# 16GB RAM 系統
innodb_buffer_pool_size = 4G
```

### PHP 記憶體限制

編輯 `docker/php/conf.d/development/php.ini`：

```ini
memory_limit = 256M  # 根據需求調整
```

## 🔄 日常維護

### 定期備份

設定自動備份 cron job：

```bash
# 編輯 crontab
crontab -e

# 添加每日備份（凌晨 3 點）
0 3 * * * /home/jarvis/project/job/rebuild_cm/2511031800_optimized/scripts/db-backup.sh >> /var/log/db-backup.log 2>&1
```

### 更新 Docker 映像

```bash
# 拉取最新映像
make update

# 重新啟動
make restart
```

### 查看日誌

```bash
# 即時查看所有日誌
make logs

# 查看特定服務
make logs-app
make logs-nginx
make logs-db
```

## 🚀 部署到生產環境

### 1. 修改環境設定

```bash
# 在 .env 中設定
ENVIRONMENT=production
```

### 2. 安全加固

- 修改所有預設密碼
- 修改預設端口
- 啟用 HTTPS（需額外配置）
- 限制 phpMyAdmin 訪問

### 3. 效能優化

- 調整 MariaDB 記憶體設定
- 啟用 OPcache
- 設定適當的日誌級別

## ✅ 完成檢查清單

安裝完成後，確認：

- [ ] Docker 和 Docker Compose 已安裝
- [ ] `.env` 檔案已正確配置
- [ ] 所有容器運行正常（`make ps`）
- [ ] 可以訪問 Nginx（http://localhost:9191）
- [ ] 可以訪問 phpMyAdmin（http://localhost:9491）
- [ ] 資料庫連接正常
- [ ] 應用程式可以正常運行
- [ ] 已設定自動備份（可選）

---

如有任何問題，請參考 README.md 或聯繫技術支援。
