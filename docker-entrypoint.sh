#!/bin/sh
cd /var/www/html
sed -i "s/Listen 80/Listen ${PORT:-80}/" /etc/apache2/ports.conf
sed -i "s/:80>/:${PORT:-80}>/" /etc/apache2/sites-available/000-default.conf
php artisan storage:link --force
php artisan migrate --force
php artisan db:seed --force
exec apache2-foreground
