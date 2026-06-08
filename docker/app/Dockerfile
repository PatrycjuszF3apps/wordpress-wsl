# Dockerfile – Ubuntu 24.04 – single container for dev with Supervisor
FROM ubuntu:24.04

# Build arguments
ARG UID
ARG GID
ARG PHP_VERSION=8.3

SHELL ["/bin/bash", "-c"]
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 LC_ALL=C.UTF-8 \
    PHP_VERSION=${PHP_VERSION}

# ----------- System packages and Apache --------------------
# libapache2-mod-php excluded to avoid conflict with FPM
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        gnupg2 curl wget ca-certificates software-properties-common \
        build-essential git mc nano gettext-base \
        apache2 supervisor && \
    rm -rf /var/lib/apt/lists/*

# ----------- Permission sync --------------------
# Remap www-data UID/GID to match the host user, avoiding volume permission issues
RUN usermod -u ${UID} -o www-data && \
    groupmod -g ${GID} -o www-data

# ----------- PHP and FPM from ondrej PPA --------------------
RUN add-apt-repository ppa:ondrej/php && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        php${PHP_VERSION}-fpm php${PHP_VERSION}-cli \
        php${PHP_VERSION}-mysql php${PHP_VERSION}-zip php${PHP_VERSION}-curl php${PHP_VERSION}-mbstring \
        php${PHP_VERSION}-soap php${PHP_VERSION}-xml php${PHP_VERSION}-fileinfo && \
    rm -rf /var/lib/apt/lists/*

# ----------- Composer --------------------------------
RUN curl -fsSL https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# ----------- Developer user --------------------
RUN useradd -m -s /bin/bash developer

# ----------- NVM for "developer" user --------------------
COPY scripts/update-nvm.sh /usr/local/bin/update-nvm.sh
RUN chmod +x /usr/local/bin/update-nvm.sh

USER developer
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash && \
    /usr/local/bin/update-nvm.sh


USER root

# ----------- WP-CLI ------------------
RUN curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp && \
    mkdir -p /var/www/.wp-cli/cache && \
    chown -R www-data:www-data /var/www/.wp-cli

# ----------- WP-CLI helper scripts (post-install configuration, etc.) --------------------
COPY scripts/wp-cli /usr/local/bin/wp-cli-scripts
RUN chmod +x /usr/local/bin/wp-cli-scripts/*.sh

# ----------- Apache config --------------------
# Enable modules required for PHP-FPM proxy
RUN a2enmod rewrite proxy_fcgi setenvif

# ----------- Entrypoint --------------------
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# ----------- Supervisor config --------------------
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# ----------- Finalize --------------------
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/usr/bin/supervisord", "-n", "-c", "/tmp/supervisord-active.conf"]
