#!/bin/bash

# PHP Docker Entrypoint Script
# 初始化 CI4 writable 目錄並啟動 PHP-FPM

set -e

# 創建必要的目錄
mkdir -p \
    /var/www/html/ci4/writable/cache \
    /var/www/html/ci4/writable/logs \
    /var/www/html/ci4/writable/session \
    /var/www/html/ci4/writable/uploads

# 設置權限
chmod -R 777 /var/www/html/ci4/writable 2>/dev/null || true

# 執行傳入的命令（預設為 php-fpm）
exec "$@"
