#!/usr/bin/env bash
set -euo pipefail

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
TARGET=/var/www/video-editor
STAGE="/var/www/video-editor-stage-${STAMP}"
VHOST=/etc/nginx/sites-enabled/mission-control.projectlunar.ai
VHOST_BACKUP_DIR=/etc/nginx/backups/mission-control
VHOST_BACKUP="${VHOST_BACKUP_DIR}/mission-control.projectlunar.ai.bak-${STAMP}"
SNIPPET=/etc/nginx/snippets/lunar-video-editor.conf

sudo mkdir -p "$STAGE"
sudo mkdir -p "$VHOST_BACKUP_DIR"
sudo tar -xzf /tmp/freecut-video-editor.tar.gz -C "$STAGE"
test -f "$STAGE/index.html"

sudo cp /tmp/nginx-video-editor.conf "$SNIPPET"
sudo cp "$VHOST" "$VHOST_BACKUP"
if ! sudo grep -qF 'include /etc/nginx/snippets/lunar-video-editor.conf;' "$VHOST"; then
  sudo sed -i '/^[[:space:]]*location \/ {/i\    include /etc/nginx/snippets/lunar-video-editor.conf;' "$VHOST"
fi

if ! sudo nginx -t; then
  sudo cp "$VHOST_BACKUP" "$VHOST"
  sudo nginx -t
  exit 1
fi

if [[ -d "$TARGET" ]]; then
  sudo mv "$TARGET" "/var/www/video-editor-backup-${STAMP}"
fi
sudo mv "$STAGE" "$TARGET"
sudo chown -R www-data:www-data "$TARGET"
sudo systemctl reload nginx
rm -f /tmp/freecut-video-editor.tar.gz /tmp/nginx-video-editor.conf
echo "DEPLOYED=${STAMP}"
