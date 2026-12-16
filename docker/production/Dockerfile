# syntax=docker/dockerfile:1
#
# Dockerfile produksi SPK Skrining Anak (Laravel + Inertia + Vue).
# Satu container: PHP-FPM + Nginx (serversideup/php), HTTP di port 8080.
# Build context = root repo:  docker build -f docker/production/Dockerfile .

############################
# 1. Dependensi PHP (Composer)
############################
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist \
        --no-interaction --no-progress --ignore-platform-reqs
COPY . .
# File dump database hanya untuk image db, jangan ikut ke image aplikasi
RUN rm -f ./*.sql ./*.backup ./*.dump \
    && composer dump-autoload --no-dev --optimize --no-scripts

############################
# 2. Build Frontend (Vite + Vue)
############################
FROM node:22-alpine AS assets
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# Tailwind memindai view pagination di vendor
COPY --from=vendor /app/vendor ./vendor
RUN npm run build

############################
# 3. Runtime: PHP-FPM + Nginx (1 Container)
############################
FROM serversideup/php:8.2-fpm-nginx-alpine

USER root
RUN install-php-extensions pdo_pgsql intl zip opcache

COPY --chown=www-data:www-data --from=vendor /app /var/www/html
COPY --chown=www-data:www-data --from=assets /app/public/build /var/www/html/public/build

# Sinkron SILKABK saat start (dijalankan setelah migration & cache bawaan image)
COPY --chmod=755 docker/production/entrypoint.d/ /etc/entrypoint.d/

RUN sed -i 's/\r$//' /etc/entrypoint.d/60-silkabk-sync.sh \
    && rm -f /var/www/html/public/hot \
    && mkdir -p /var/www/html/storage/app/public \
                /var/www/html/storage/framework/cache/data \
                /var/www/html/storage/framework/sessions \
                /var/www/html/storage/framework/views \
                /var/www/html/storage/logs \
                /var/www/html/bootstrap/cache \
    && chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

USER www-data
