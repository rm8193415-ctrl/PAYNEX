FROM php:8.3-apache

# System libraries needed by the PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpng-dev libjpeg-dev libfreetype6-dev libzip-dev libonig-dev \
    libmagickwand-dev libcurl4-openssl-dev \
    && rm -rf /var/lib/apt/lists/*

# PHP extensions required by PipraPay
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" gd pdo pdo_mysql mysqli zip mbstring bcmath curl fileinfo \
    && pecl install imagick \
    && docker-php-ext-enable imagick

# Apache: enable .htaccess rewrite rules and listen on Render's $PORT
RUN a2enmod rewrite \
    && sed -ri 's!AllowOverride None!AllowOverride All!g' /etc/apache2/apache2.conf \
    && sed -ri 's!Listen 80!Listen ${PORT}!g' /etc/apache2/ports.conf \
    && sed -ri 's!<VirtualHost \*:80>!<VirtualHost *:${PORT}>!g' /etc/apache2/sites-available/000-default.conf \
    && echo "ServerName localhost" >> /etc/apache2/apache2.conf

# Render terminates HTTPS at its proxy: tell PHP the request was HTTPS so asset URLs use https://
RUN echo 'SetEnvIf X-Forwarded-Proto "https" HTTPS=on' > /etc/apache2/conf-available/forwarded-https.conf \
    && a2enconf forwarded-https

ENV PORT=10000

# PHP settings
RUN { echo "allow_url_fopen=On"; echo "file_uploads=On"; echo "upload_max_filesize=20M"; echo "post_max_size=25M"; } > /usr/local/etc/php/conf.d/piprapay.ini

WORKDIR /var/www/html
COPY . /var/www/html/

# Startup script: rebuilds pp-config.php from DB_* environment variables
RUN mv /var/www/html/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh \
    && sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
    && chmod +x /usr/local/bin/docker-entrypoint.sh

# Installer is no longer needed once config comes from environment variables
RUN rm -rf /var/www/html/pp-content/pp-install

RUN chown -R www-data:www-data /var/www/html && chmod -R 755 /var/www/html

EXPOSE 10000

CMD ["docker-entrypoint.sh"]
