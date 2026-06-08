#!/bin/bash
set -e

WP_PATH="/var/www/html"
LANG_CODE="$1"

# en_US is the built-in default — no language pack to install or activate.
if [ -z "${LANG_CODE}" ] || [ "${LANG_CODE}" = "en_US" ]; then
  echo "WP_ENV_LANG is en_US (default) — skipping language setup."
  exit 0
fi

echo "Setting up language '${LANG_CODE}'..."
wp language core install "${LANG_CODE}" --path="${WP_PATH}"
wp site switch-language "${LANG_CODE}" --path="${WP_PATH}"
