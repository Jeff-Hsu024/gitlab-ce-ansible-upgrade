#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/home/antigravity/gitlab-ce"
SNAP_DIR="${BASE_DIR}/snapshots/baseline-19.5.11"
TAR_FILE="${SNAP_DIR}/gitlab-19.5.11-volumes.tar"

if [ ! -f "${TAR_FILE}" ]; then
  echo "ERROR: Baseline snapshot not found at ${TAR_FILE}" >&2
  exit 1
fi

echo "[Restore] Stopping gitlab-ce..."
cd "${BASE_DIR}"
docker compose down

echo "[Restore] Restoring volumes from ${TAR_FILE}..."
docker run --rm --entrypoint sh \
  -v "${BASE_DIR}/volumes:/volumes" \
  -v "${SNAP_DIR}:/backup:ro" \
  gitlab/gitlab-ce:19.5.11-ce.0 \
  -c 'rm -rf /volumes/config /volumes/data /volumes/logs && tar -xpf /backup/gitlab-19.5.11-volumes.tar -C /volumes'

echo "[Restore] Restoring docker-compose.yml, .env, and .chieh_token..."
cp -f "${SNAP_DIR}/docker-compose.yml" "${BASE_DIR}/docker-compose.yml"
cp -f "${SNAP_DIR}/.env" "${BASE_DIR}/.env"
cp -f "${SNAP_DIR}/.chieh_token" "${BASE_DIR}/ansible/.chieh_token"
chmod 600 "${BASE_DIR}/ansible/.chieh_token"

echo "[Restore] Starting GitLab CE 19.5.11-ce.0..."
docker compose up -d

echo "[Restore] Waiting for GitLab CE 19.5.11-ce.0 HTTP 200..."
for i in $(seq 1 60); do
  CODE=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 5 http://localhost:8080/users/sign_in || true)
  HEALTH=$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{end}}' gitlab-ce 2>/dev/null || true)
  if [ "${CODE}" = "200" ] && [ "${HEALTH}" = "healthy" ]; then
    VER=$(docker exec gitlab-ce head -n 1 /opt/gitlab/version-manifest.txt)
    echo "[Restore] READY: ${VER} (HTTP=200, HEALTH=healthy)"
    exit 0
  fi
  sleep 10
done

echo "[Restore] TIMEOUT waiting for GitLab 19.5.11-ce.0" >&2
exit 1
