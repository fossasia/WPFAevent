# Development tooling image for WPFAevent: PHP 8.2, Composer 2, Node.js 24 and npm.
# The versions match the GitHub Actions workflows (phpcs/phpstan/phpunit use PHP 8.2,
# eslint uses Node.js 24). Alpine 3.24 is pinned because it is what ships Node.js 24.
FROM composer:2 AS composer

FROM php:8.2-cli-alpine3.24

# bash runs bin/install-wp-tests.sh, git is used by Composer and the MariaDB client
# prepares the test database. The base image already provides the dom, mbstring, xml
# and xmlwriter extensions; only mysqli (WordPress) and zip (Composer) are compiled.
RUN apk add --no-cache bash git mariadb-client nodejs npm libzip \
	&& apk add --no-cache --virtual .build-deps libzip-dev \
	&& docker-php-ext-install -j"$(nproc)" mysqli zip \
	&& apk del .build-deps

# The Alpine MariaDB client requires TLS by default; the local MySQL container
# uses a self-signed certificate on a private Docker network.
RUN mkdir -p /etc/my.cnf.d \
	&& printf '[client]\nssl=0\n' > /etc/my.cnf.d/docker-dev.cnf

COPY --from=composer /usr/bin/composer /usr/local/bin/composer

# Containers run as the host user (see docker-compose.yml), so every writable path
# lives under /tmp, which docker-compose.yml backs with the tools_cache volume.
ENV HOME=/tmp/home \
	COMPOSER_HOME=/tmp/composer \
	COMPOSER_PROCESS_TIMEOUT=0 \
	npm_config_cache=/tmp/npm-cache \
	npm_config_update_notifier=false

WORKDIR /app
