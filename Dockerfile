FROM php:8.4-cli AS build

RUN apt-get update && apt-get install -y --no-install-recommends \
    git unzip libzip-dev libpng-dev libonig-dev libxml2-dev libsqlite3-dev \
    curl ca-certificates gnupg \
    && docker-php-ext-install pdo pdo_mysql pdo_sqlite mbstring zip exif pcntl bcmath \
    && curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app
COPY . .

RUN composer install --no-dev --optimize-autoloader --no-interaction --prefer-dist
RUN if [ -f package.json ]; then npm install && npm run build; fi
RUN mkdir -p storage/framework/{sessions,views,cache} storage/logs bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache \
    && rm -rf public/storage \
    && php artisan storage:link

CMD ["sh", "-c", "touch /tmp/database.sqlite && php artisan migrate:fresh --seed --force && php -S 0.0.0.0:${PORT:-8080} -t public"]