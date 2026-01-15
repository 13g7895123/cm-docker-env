# 資料庫初始化腳本目錄

此目錄中的 `.sql` 或 `.sh` 腳本會在容器首次啟動時自動執行。

## 使用方式

1. 將初始化 SQL 腳本放在此目錄
2. 檔案會按字母順序執行
3. 建議使用數字前綴控制執行順序：
   - `01-create-databases.sql`
   - `02-init-schema.sql`
   - `03-insert-data.sql`

## 注意事項

- 腳本只在資料庫目錄為空時執行
- 如需重新執行，請刪除 `docker/mariadb/data/` 目錄內容
- 或使用 `docker compose down -v` 刪除 volume

## 範例

```sql
-- 01-init.sql
CREATE DATABASE IF NOT EXISTS my_database;
USE my_database;

CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL
);
```
