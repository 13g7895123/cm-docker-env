# 備份目錄

此目錄用於存放資料庫備份檔案。

## 目錄結構

```
backups/
└── database/          # 資料庫備份
    ├── dbname_20260115_030000.sql.gz
    └── ...
```

## 備份命令

```bash
# 執行備份
make db-backup

# 或直接執行腳本
./scripts/db-backup.sh
```

## 還原命令

```bash
# 執行還原
make db-restore

# 或直接執行腳本
./scripts/db-restore.sh
```

## 自動清理

備份腳本會自動刪除超過 7 天的舊備份。

## 建議

1. 定期執行備份（設定 cron job）
2. 將重要備份複製到其他位置
3. 定期測試還原流程
