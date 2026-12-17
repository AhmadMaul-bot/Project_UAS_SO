#!/usr/bin/env bash
# Bangun image API dengan builder klasik (compose build butuh buildx >= 0.17, yang belum ada di VM)
set -euo pipefail
sudo env DOCKER_BUILDKIT=0 docker build -t toko-api:local "$HOME/proyek-uas/toko-umkm/api"
sudo docker image inspect toko-api:local -f 'toko-api:local dibangun {{.Created}} user={{.Config.User}}'
