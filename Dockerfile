FROM php:7.4-fpm

# 設置時區
ENV TZ=Asia/Taipei
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# 安裝系統依賴和 PHP 擴展（合併 RUN 減少層數）
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    libicu-dev \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libwebp-dev \
    libxpm-dev \
    # 配置 GD 擴展
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    # 安裝 PHP 擴展
    && docker-php-ext-install -j$(nproc) \
        gd \
        zip \
        pdo_mysql \
        mysqli \
        mbstring \
        xml \
        exif \
        pcntl \
        bcmath \
        intl \
    # 啟用擴展
    && docker-php-ext-enable intl gd opcache \
    # 清理 apt 緩存
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 複製 OPcache 配置
COPY docker/php/conf.d/opcache.ini /usr/local/etc/php/conf.d/opcache.ini

# 安裝 Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# 設置工作目錄
WORKDIR /var/www/html

# 創建必要的目錄並設置權限
RUN mkdir -p \
    /var/www/html/ci4/writable/cache \
    /var/www/html/ci4/writable/logs \
    /var/www/html/ci4/writable/session \
    /var/www/html/ci4/writable/uploads \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 775 /var/www/html

# 複製自定義 entrypoint
COPY docker/php/docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["php-fpm"]
