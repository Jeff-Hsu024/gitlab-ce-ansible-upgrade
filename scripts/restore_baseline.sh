#!/usr/bin/env bash
# ==============================================================================
# restore_baseline.sh
# ------------------------------------------------------------------------------
# 用途：從 backup_baseline.sh 建立的冷備份快照完整還原 GitLab CE
#       （volumes、docker-compose.yml、.env 與測試 Token），並等待服務就緒。
# 用法：./scripts/restore_baseline.sh [snapshot_name]
#       預設 snapshot_name 為 "baseline-19.5.11"
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SNAPSHOT_NAME="${1:-baseline-19.5.11}"
SNAP_DIR="${BASE_DIR}/snapshots/${SNAPSHOT_NAME}"

# 相容新版 (gitlab-volumes.tar) 與舊版命名 (gitlab-19.5.11-volumes.tar)
if [ -f "${SNAP_DIR}/gitlab-volumes.tar" ]; then
  TAR_NAME="gitlab-volumes.tar"
elif [ -f "${SNAP_DIR}/gitlab-19.5.11-volumes.tar" ]; then
  TAR_NAME="gitlab-19.5.11-volumes.tar"
else
  echo "ERROR: 在 ${SNAP_DIR} 找不到備份封存檔 (gitlab-volumes.tar)" >&2
  exit 1
fi

GITLAB_IMAGE="$(awk '/^[[:space:]]*image:[[:space:]]*/ {print $2; exit}' "${SNAP_DIR}/docker-compose.yml")"
if [ -z "${GITLAB_IMAGE}" ]; then
  echo "ERROR: 無法從 ${SNAP_DIR}/docker-compose.yml 解析 image 設定" >&2
  exit 1
fi

echo "[Restore] Snapshot source : ${SNAP_DIR}/${TAR_NAME}"
echo "[Restore] Target image    : ${GITLAB_IMAGE}"

# 1. 停止目前執行中的容器
echo "[Restore] Stopping gitlab-ce..."
cd "${BASE_DIR}"
docker compose down

# 2. 清空現有 volumes 並還原快照（保留原本的 UID/GID 與權限）
echo "[Restore] Restoring volumes from ${TAR_NAME}..."
docker run --rm --entrypoint sh \
  -v "${BASE_DIR}/volumes:/volumes" \
  -v "${SNAP_DIR}:/backup:ro" \
  "${GITLAB_IMAGE}" \
  -c "rm -rf /volumes/config /volumes/data /volumes/logs && tar -xpf /backup/${TAR_NAME} -C /volumes"

# 3. 還原 Compose 設定檔與測試 Token
echo "[Restore] Restoring docker-compose.yml, .env, and token..."
cp -f "${SNAP_DIR}/docker-compose.yml" "${BASE_DIR}/docker-compose.yml"
if [ -f "${SNAP_DIR}/.env" ]; then
  cp -f "${SNAP_DIR}/.env" "${BASE_DIR}/.env"
fi
if [ -f "${SNAP_DIR}/.chieh_token" ]; then
  cp -f "${SNAP_DIR}/.chieh_token" "${BASE_DIR}/ansible/.chieh_token"
  chmod 600 "${BASE_DIR}/ansible/.chieh_token"
fi

# 4. 啟動還原後的 GitLab CE 並等待服務完全就緒
echo "[Restore] Starting GitLab CE (${GITLAB_IMAGE})..."
docker compose up -d

echo "[Restore] Waiting for GitLab CE HTTP 200 and healthy status..."
for i in $(seq 1 60); do
  CODE="$(curl -sS -o /dev/null -w "%{http_code}" --max-time 5 http://localhost:8080/users/sign_in || true)"
  HEALTH="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{end}}' gitlab-ce 2>/dev/null || true)"
  if [ "${CODE}" = "200" ] && [ "${HEALTH}" = "healthy" ]; then
    VER="$(docker exec gitlab-ce head -n 1 /opt/gitlab/version-manifest.txt)"
    echo "[Restore] READY: ${VER} (HTTP=200, HEALTH=healthy)"
    exit 0
  fi
  sleep 10
done

echo "[Restore] TIMEOUT waiting for GitLab CE to become ready" >&2
exit 1
