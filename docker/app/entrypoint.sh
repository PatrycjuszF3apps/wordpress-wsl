#!/bin/bash
set -e

PHP_VERSION=${PHP_VERSION:-8.3}
APP_PORT=${APP_PORT:-80}

VHOST_TEMPLATE="/etc/apache2/sites-available/virtualhost.conf.template"
VHOST_ACTIVE="/etc/apache2/sites-available/virtualhost.conf"
SUPERVISORD_TEMPLATE="/etc/supervisor/conf.d/supervisord.conf"
SUPERVISORD_ACTIVE="/tmp/supervisord-active.conf"

echo "PHP_VERSION=${PHP_VERSION}"
echo "APP_PORT=${APP_PORT}"

# When SERVER_NAME is empty, fall back to localhost (port-based access).
if [ -z "${SERVER_NAME}" ]; then
  SERVER_NAME="localhost"
  echo "SERVER_NAME not set — using localhost (port-based access)"
fi
export SERVER_NAME

# Set Apache to listen on APP_PORT instead of the default 80.
echo "Listen ${APP_PORT}" > /etc/apache2/ports.conf

# Compute WP_URL for wp-cli tasks running via docker exec (CLI has no HTTP_HOST).
if [ "${APP_PORT}" = "80" ]; then
  WP_URL="http://${SERVER_NAME}"
else
  WP_URL="http://${SERVER_NAME}:${APP_PORT}"
fi
echo "WP_URL=${WP_URL}" > /run/wp-config.env

echo "SERVER_NAME=${SERVER_NAME}"
echo "WP_URL=${WP_URL}"

while [ ! -f "${VHOST_TEMPLATE}" ]; do
  echo "Waiting for vhost file: ${VHOST_TEMPLATE}..."
  sleep 1
done

envsubst '${PHP_VERSION} ${SERVER_NAME} ${APP_PORT}' < "${VHOST_TEMPLATE}" > "${VHOST_ACTIVE}"
envsubst '${PHP_VERSION}' < "${SUPERVISORD_TEMPLATE}" > "${SUPERVISORD_ACTIVE}"

echo "Activating vhost..."
a2ensite virtualhost.conf || true
a2dissite 000-default.conf || true

echo "Handing off to Supervisor..."
exec "$@"
