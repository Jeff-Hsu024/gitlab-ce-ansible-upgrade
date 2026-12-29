#!/usr/bin/env bash
# ==============================================================================
# backup_baseline.sh
# ------------------------------------------------------------------------------
# 用途：建立 GitLab CE 的一致性冷備份快照（volumes、Compose 設定與測試 Token），
#       供升版壓測或故障回復時透過 restore_baseline.sh 快速還原。
# 用法：./scripts/backup_baseline.sh [snapshot_name]
#       預設 snapshot_name 為 "baseline-19.5.11"
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SNAPSHOT_NAME="${1:-baseline-19.5.11}"
SNAP_DIR="${BASE_DIR}/snapshots/${SNAPSHOT_NAME}"
TAR_FILE="${SNAP_DIR}/gitlab-volumes.tar"

# 從 docker-compose.yml 讀取目前使用的 GitLab 映像作為 tar 工具容器
GITLAB_IMAGE="$(awk '/^[[:space:]]*image:[[:space:]]*/ {print $2; exit}' "${BASE_DIR}/docker-compose.yml")"
if [ -z "${GITLAB_IMAGE}" ]; then
  echo "ERROR: 無法從 ${BASE_DIR}/docker-compose.yml 解析 image 設定" >&2
  exit 1
fi

echo "[Backup] Snapshot target : ${SNAP_DIR}"
echo "[Backup] Compose image   : ${GITLAB_IMAGE}"
mkdir -p "${SNAP_DIR}"

# 1. 先停止容器以確保 PostgreSQL / Redis / Gitaly 磁碟資料一致性（冷備份）
echo "[Backup] Stopping gitlab-ce for consistent cold backup..."
cd "${BASE_DIR}"
docker compose down

# 2. 備份 Compose 設定檔與測試帳號 Token（若存在）
echo "[Backup] Copying docker-compose.yml and .env..."
cp -f "${BASE_DIR}/docker-compose.yml" "${SNAP_DIR}/docker-compose.yml"
if [ -f "${BASE_DIR}/.env" ]; then
  cp -f "${BASE_DIR}/.env" "${SNAP_DIR}/.env"
fi
if [ -f "${BASE_DIR}/ansible/.chieh_token" ]; then
  cp -f "${BASE_DIR}/ansible/.chieh_token" "${SNAP_DIR}/.chieh_token"
  chmod 600 "${SNAP_DIR}/.chieh_token"
fi

# 3. 透過容器內 root 權限打包 volumes/（保留 UID/GID 與權限設定）
echo "[Backup] Archiving volumes (config, data, logs) to ${TAR_FILE}..."
docker run --rm --entrypoint sh \
  -v "${BASE_DIR}/volumes:/volumes:ro" \
  -v "${SNAP_DIR}:/backup" \
  "${GITLAB_IMAGE}" \
  -c 'tar -cpf /backup/gitlab-volumes.tar -C /volumes config data logs'

echo "[Backup] Snapshot files:"
ls -lh "${SNAP_DIR}"

# 4. 重新啟動 GitLab CE 並等待服務恢復就緒
echo "[Backup] Restarting GitLab CE..."
docker compose up -d

echo "[Backup] Waiting for GitLab CE HTTP 200 and healthy status..."
for i in $(seq 1 60); do
  CODE="$(curl -sS -o /dev/null -w "%{http_code}" --max-time 5 http://localhost:8080/users/sign_in || true)"
  HEALTH="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{end}}' gitlab-ce 2>/dev/null || true)"
  if [ "${CODE}" = "200" ] && [ "${HEALTH}" = "healthy" ]; then
    VER="$(docker exec gitlab-ce head -n 1 /opt/gitlab/version-manifest.txt)"
    echo "[Backup] DONE: ${VER} restarted and ready (snapshot: ${SNAPSHOT_NAME})"
    exit 0
  fi
  sleep 10
done

echo "[Backup] TIMEOUT waiting for GitLab CE to become ready after backup" >&2
exit 1
