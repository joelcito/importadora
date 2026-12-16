FROM node:22.22-bookworm-slim AS spa
WORKDIR /ui
COPY frontend-app/ .
RUN npm ci && npm run build

FROM php:8.3-apache
RUN apt-get update && apt-get install -y --no-install-recommends libpq-dev libicu-dev unzip git \
    && docker-php-ext-install pdo_pgsql intl opcache \
    && a2enmod rewrite headers \
    && sed -i 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf \
    && printf 'DirectoryIndex disabled\nDirectoryIndex index.html index.php\nHeader always set X-Content-Type-Options "nosniff"\nHeader always set X-Frame-Options "DENY"\n' > /etc/apache2/conf-enabled/panel.conf
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
WORKDIR /var/www/html
COPY . .
RUN mkdir -p storage/framework/sessions storage/framework/cache/data storage/framework/views storage/logs bootstrap/cache && composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader \
    && chown -R www-data:www-data storage bootstrap/cache
COPY --from=spa /ui/dist/spa/ public/
CMD ["sh","-ec","php artisan migrate --force --no-interaction && php artisan db:seed --force --no-interaction && exec apache2-foreground"]
