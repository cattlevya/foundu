FROM php:8.4-apache
RUN apt-get update && apt-get install -y libpq-dev libsqlite3-dev libzip-dev libpng-dev libjpeg-dev libfreetype6-dev libonig-dev libxml2-dev libcurl4-openssl-dev libicu-dev unzip git curl nodejs npm && docker-php-ext-install pdo_pgsql pgsql pdo_sqlite mbstring xml curl zip gd bcmath intl && a2enmod rewrite && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
COPY . .
RUN composer install --no-dev --optimize-autoloader --no-interaction && npm install --no-audit --no-fund && npm run build && touch database/database.sqlite && chown -R www-data:www-data storage bootstrap/cache database && chmod -R 775 storage bootstrap/cache database
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf
EXPOSE 80
CMD ["sh", "-c", "sed -i \"s/Listen 80/Listen ${PORT:-80}/\" /etc/apache2/ports.conf; sed -i \"s/:80>/:${PORT:-80}>/\" /etc/apache2/sites-available/000-default.conf; php artisan storage:link --force; php artisan migrate --force; php artisan db:seed --force; apache2-foreground"]
