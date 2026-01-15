# CM Class - 碳管理系統開發環境

這是一個基於 Docker 的 PHP 開發環境，用於碳管理系統（CM Class）。

## 📋 目錄

- [專案概述](#專案概述)
- [系統需求](#系統需求)
- [快速開始](#快速開始)
- [使用方法](#使用方法)
- [專案結構](#專案結構)
- [配置說明](#配置說明)
- [常見問題](#常見問題)
- [維護與備份](#維護與備份)

## 🎯 專案概述

這是一個 Docker Compose 專案，包含以下服務：

- **PHP 7.4-FPM**: 應用伺服器
- **Nginx**: Web 伺服器
- **MariaDB 10.11**: 資料庫伺服器
- **phpMyAdmin**: 資料庫管理工具

## 💻 系統需求

- Docker Engine 20.10+
- Docker Compose 2.0+
- 至少 4GB 可用記憶體
- 至少 10GB 可用磁碟空間

## 🚀 快速開始

### 1. 複製並配置環境變數

```bash
# 複製環境變數範例檔案
cp .env.example .env

# 編輯 .env 檔案，設定必要的配置
nano .env  # 或使用其他編輯器
```

**必須設定的變數：**
- `PROJECT_PATH`: 您的專案程式碼路徑
- `DB_ROOT_PASSWORD`: 資料庫 root 密碼
- `DB_PASSWORD`: 應用程式資料庫密碼

### 2. 檢查環境配置

```bash
make check
# 或
./scripts/check-env.sh
```

### 3. 啟動服務

```bash
make start
# 或
./scripts/start.sh
```

### 4. 訪問服務

啟動成功後，您可以訪問：

- **Nginx**: http://localhost:9191
- **Backend**: http://localhost:9291
- **phpMyAdmin**: http://localhost:9491
- **MariaDB**: localhost:9391

## 📖 使用方法

### 常用命令（使用 Makefile）

```bash
# 啟動服務
make start

# 停止服務
make stop

# 重啟服務
make restart

# 重新建置並啟動
make build

# 查看所有容器日誌
make logs

# 查看特定服務日誌
make logs-app    # PHP-FPM
make logs-nginx  # Nginx
make logs-db     # MariaDB

# 查看容器狀態
make ps

# 進入容器 Shell
make shell       # 進入 App 容器
make shell-db    # 進入資料庫容器

# 資料庫操作
make db-backup   # 備份資料庫
make db-import   # 匯入資料庫
make db-restore  # 還原資料庫

# 環境檢查
make check

# 查看所有可用命令
make help
```

### 直接使用腳本

```bash
# 啟動
./scripts/start.sh

# 停止
./scripts/stop.sh

# 重啟
./scripts/restart.sh

# 備份資料庫
./scripts/db-backup.sh
```

## 📁 專案結構

```
.
├── docker/                      # Docker 相關配置
│   ├── mariadb/
│   │   ├── conf.d/             # MariaDB 配置
│   │   ├── data/               # 資料庫數據（已忽略）
│   │   ├── logs/               # 資料庫日誌
│   │   └── initdb.d/           # 初始化 SQL 腳本
│   ├── nginx/
│   │   └── conf.d/             # Nginx 配置
│   └── php/
│       ├── conf.d/             # PHP 配置
│       │   ├── development/    # 開發環境配置
│       │   └── production/     # 生產環境配置
│       └── docker-entrypoint.sh
├── scripts/                    # 管理腳本
│   ├── start.sh               # 啟動腳本
│   ├── stop.sh                # 停止腳本
│   ├── restart.sh             # 重啟腳本
│   ├── check-env.sh           # 環境檢查
│   ├── db-backup.sh           # 資料庫備份
│   ├── db-import.sh           # 資料庫匯入
│   └── db-restore.sh          # 資料庫還原
├── backups/                   # 備份目錄
│   └── database/             # 資料庫備份
├── database/                  # 資料庫相關（需從舊專案複製）
├── .env                       # 環境變數（需手動創建）
├── .env.example              # 環境變數範例
├── .gitignore                # Git 忽略設定
├── docker-compose.yml        # Docker Compose 配置
├── Dockerfile                # PHP 容器定義
├── Makefile                  # 快捷命令定義
└── README.md                 # 本文檔
```

## ⚙️ 配置說明

### 環境變數（.env）

| 變數 | 說明 | 預設值 |
|------|------|--------|
| PROJECT | 專案名稱 | cm251103 |
| PROJECT_PATH | 專案程式碼路徑 | 需設定 |
| NGINX_PORT | Nginx 端口 | 9191 |
| BACKEND_PORT | Backend 端口 | 9291 |
| DB_PORT | 資料庫端口 | 9391 |
| PMA_PORT | phpMyAdmin 端口 | 9491 |
| ENVIRONMENT | 環境類型 | development |
| DB_ROOT_PASSWORD | 資料庫 root 密碼 | 需設定 |
| DB_PASSWORD | 應用資料庫密碼 | 需設定 |

### PHP 配置

PHP 配置檔案位於 `docker/php/conf.d/`：

- **development/**: 開發環境配置（顯示錯誤）
- **production/**: 生產環境配置（隱藏錯誤）

通過 `.env` 中的 `ENVIRONMENT` 變數切換。

### MariaDB 配置

配置檔案：`docker/mariadb/conf.d/my.cnf`

主要設定：
- 字元集：utf8mb4
- 時區：Asia/Taipei
- InnoDB Buffer Pool：1GB
- 最大連接數：1000

## ❓ 常見問題

### 1. 端口被占用

如果遇到端口被占用的錯誤，請修改 `.env` 中的端口設定。

### 2. 權限問題

確保 Docker 有權限訪問 `PROJECT_PATH` 目錄：

```bash
chmod -R 755 /path/to/your/project
```

### 3. 資料庫連接失敗

確保：
- 資料庫容器已啟動且健康
- `.env` 中的資料庫密碼正確
- 應用配置檔案使用正確的資料庫主機名（`db`）

### 4. CI4 writable 目錄權限

容器啟動時會自動設定權限，如有問題可手動執行：

```bash
docker compose exec app chmod -R 777 /var/www/html/ci4/writable
```

## 🔧 維護與備份

### 自動備份

`db-backup.sh` 腳本會：
- 備份所有應用資料庫
- 壓縮備份檔案
- 自動清理 7 天前的舊備份

建議設定 cron job 定期執行：

```bash
# 每天凌晨 3 點備份
0 3 * * * /path/to/project/scripts/db-backup.sh
```

### 手動備份

```bash
make db-backup
```

### 還原資料庫

```bash
make db-restore
# 然後選擇要還原的備份檔案
```

## 📝 版本資訊

- PHP: 7.4-FPM
- MariaDB: 10.11
- Nginx: Alpine Latest
- phpMyAdmin: Latest

## 🔒 安全建議

1. **不要將 `.env` 提交到版本控制**
2. **定期更新 Docker 映像**
3. **使用強密碼**
4. **生產環境請修改預設端口**
5. **啟用 HTTPS（生產環境）**

## 📞 技術支援

如有問題，請聯繫專案維護人員或查看：

- Docker 文檔：https://docs.docker.com/
- PHP 文檔：https://www.php.net/
- MariaDB 文檔：https://mariadb.org/documentation/

---

最後更新：2026-01-15
