# 優化專案遷移指南

本文檔說明如何從舊專案遷移到優化後的專案結構。

## 📋 優化項目總覽

### ✅ 已完成的優化

#### 1. **安全性改進**
- ✅ 創建了 `.gitignore` 防止敏感資料洩露
- ✅ 所有密碼改為從 `.env` 讀取（不再硬編碼）
- ✅ 提供 `.env.example` 範本

#### 2. **Docker 配置優化**
- ✅ 優化 Dockerfile，減少層數，加入 OPcache
- ✅ 改進 docker-compose.yml：
  - 添加健康檢查（healthcheck）
  - 改用 volumes 而非 bind mount 存儲資料庫
  - 環境變數統一管理
  - 使用 `depends_on` 確保啟動順序
- ✅ 創建自定義 entrypoint 腳本

#### 3. **專案結構優化**
- ✅ 統一 `scripts/` 目錄管理所有腳本
- ✅ 分離開發和生產環境的 PHP 配置
- ✅ 創建 `backups/` 目錄管理備份

#### 4. **管理工具改進**
- ✅ 創建 Makefile 簡化常用命令
- ✅ 新增管理腳本：
  - `start.sh` - 啟動服務（改進版）
  - `stop.sh` - 停止服務
  - `restart.sh` - 重啟服務
  - `check-env.sh` - 環境檢查
  - `db-backup.sh` - 資料庫備份
  - `db-import.sh` - 資料庫匯入（簡化版）
  - `db-restore.sh` - 資料庫還原

#### 5. **文檔完善**
- ✅ 詳細的 README.md
- ✅ SETUP.md 安裝指南
- ✅ 各目錄的說明文檔

#### 6. **配置文件優化**
- ✅ PHP 配置（開發/生產分離）
- ✅ OPcache 配置
- ✅ Nginx 配置（包含健康檢查端點）
- ✅ MariaDB 配置（效能優化）

## 🔄 遷移步驟

### 第一步：複製舊專案的必要檔案

```bash
cd /home/jarvis/project/job/rebuild_cm/2511031800_optimized

# 1. 複製主配置檔案（如果需要）
cp ../2511031800/main_cfg.php ./
cp ../2511031800/main_db_cfg.php ./

# 2. 複製資料庫相關檔案（如果需要）
# 注意：您可能需要根據實際情況調整路徑
# cp -r ../2511031800/database ./
```

### 第二步：配置環境變數

```bash
# 複製並編輯 .env
cp .env.example .env
nano .env

# 必須修改：
# - PROJECT_PATH：指向您的 PHP 專案路徑
# - DB_ROOT_PASSWORD：設定強密碼
# - DB_PASSWORD：設定強密碼
# - 其他端口（如有衝突）
```

### 第三步：檢查環境

```bash
make check
```

### 第四步：啟動新專案

```bash
make start
```

### 第五步：匯入資料庫（如需要）

```bash
# 方式 1：使用優化腳本
make db-import

# 方式 2：使用舊專案腳本（需先複製）
./database/import_databases.sh

# 方式 3：使用 phpMyAdmin
# 訪問 http://localhost:9491
```

## 📊 新舊對比

| 項目 | 舊專案 | 優化後專案 |
|------|--------|------------|
| 密碼管理 | 硬編碼在多個檔案 | 統一在 .env |
| .gitignore | ❌ 無 | ✅ 完整 |
| 健康檢查 | ❌ 無 | ✅ 有 |
| 腳本管理 | 分散各處 | 統一在 scripts/ |
| 環境分離 | ❌ 無 | ✅ dev/prod 分離 |
| 文檔 | 簡單 README | 詳細文檔 |
| 快捷命令 | ❌ 無 | ✅ Makefile |
| 備份功能 | 手動 | 自動化腳本 |
| OPcache | ❌ 無 | ✅ 已配置 |

## ⚠️ 我的處理界限

### ✅ 已處理（不含資料庫數據）

1. **專案結構**
   - 完整的目錄結構
   - 配置文件模板
   - 管理腳本

2. **Docker 環境**
   - Dockerfile
   - docker-compose.yml
   - 各服務配置文件

3. **文檔和工具**
   - README.md
   - SETUP.md
   - Makefile
   - 管理腳本集

### ⏭️ 未處理（需您手動處理）

1. **資料庫數據**
   - `docker/mariadb/data/` 目錄內容
   - SQL 備份檔案
   - 現有的 SQL dump 檔案

2. **應用程式碼**
   - 您的 PHP 專案主代碼
   - `PROJECT_PATH` 指向的內容

3. **資料庫匯入腳本**
   - `database/import_databases.sh` 需從舊專案複製
   - `database/exception/import_specific.sh` 需從舊專案複製
   - 相關的 config.json 檔案

4. **特定配置**
   - `main_cfg.php` - 需從舊專案複製並調整
   - `main_db_cfg.php` - 需從舊專案複製並調整
   - 其他應用特定配置

## 🎯 下一步建議

### 立即執行

1. **設定 .env 檔案**
   ```bash
   cd /home/jarvis/project/job/rebuild_cm/2511031800_optimized
   cp .env.example .env
   nano .env  # 編輯必要參數
   ```

2. **檢查環境**
   ```bash
   make check
   ```

3. **從舊專案複製必要檔案**
   ```bash
   # 根據需要複製 main_cfg.php, main_db_cfg.php 等
   # 複製 database/ 目錄（如需使用現有匯入腳本）
   ```

4. **啟動測試**
   ```bash
   make start
   make ps
   make logs
   ```

### 後續優化

1. **設定自動備份**
   ```bash
   crontab -e
   # 添加: 0 3 * * * /path/to/scripts/db-backup.sh
   ```

2. **測試所有功能**
   - Web 訪問測試
   - 資料庫連接測試
   - 應用功能測試

3. **效能調優**
   - 根據實際使用調整 MariaDB 記憶體設定
   - 調整 PHP 記憶體限制
   - 監控日誌並優化

## 📝 重要提醒

1. **不要直接刪除舊專案**，在確認新專案完全正常運行前保留舊專案
2. **敏感資料保護**：確保 `.env` 檔案不會被提交到 Git
3. **備份資料**：在進行任何重大變更前先備份資料庫
4. **測試環境**：建議先在測試環境驗證，再應用到生產環境

## ✅ 驗證清單

在完成遷移後，請確認：

- [ ] .env 檔案已正確配置
- [ ] Docker 容器全部運行正常
- [ ] 網站可以正常訪問
- [ ] 資料庫連接正常
- [ ] phpMyAdmin 可以登入
- [ ] 應用功能測試通過
- [ ] 已設定自動備份（可選）
- [ ] 所有敏感資料已從版本控制中排除

## 💡 常用命令速查

```bash
# 啟動
make start

# 停止
make stop

# 重啟
make restart

# 查看狀態
make ps

# 查看日誌
make logs

# 環境檢查
make check

# 備份資料庫
make db-backup

# 還原資料庫
make db-restore

# 進入容器
make shell

# 查看所有命令
make help
```

---

如有任何問題，請參考 README.md 和 SETUP.md 獲取詳細資訊。
