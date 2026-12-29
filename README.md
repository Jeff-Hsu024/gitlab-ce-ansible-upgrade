# GitLab CE Docker Compose + Ansible Upgrade & Verification

以 **Docker Compose** 部署 GitLab CE，並透過 **Ansible** 自動化執行升版（只修改 `docker-compose.yml` 的 `image` 版本號）、System Check 與 Function Check 的完整實作與 5 輪實測紀錄。

## 目錄結構

```text
.
├── docker-compose.yml                # GitLab CE Docker Compose（直接指定 image 版本號）
├── .env                              # 環境變數（Port、Hostname、Timezone）
├── scripts/
│   └── restore_baseline_19_5_11.sh   # 從冷備份快照還原 19.5.11-ce.0 基準狀態
└── ansible/
    ├── ansible.cfg                   # Ansible 設定（預設載入 inventory/hosts.yml）
    ├── README.md                     # Ansible 詳細指令說明
    ├── inventory/
    │   ├── hosts.yml                 # 目標主機清單（含遠端 SSH 範例）
    │   └── group_vars/
    │       └── gitlab.yml            # 測試帳號、專案、路徑與等待參數
    ├── playbooks/
    │   ├── setup_once.yml            # A. 一次性前置作業（建 user / token / project / 初始 push）
    │   ├── upgrade.yml               # C.1 升版（down+curl → 只改 image version → up+curl → 遷移檢查）
    │   ├── system_check.yml          # C.2 System Check（docker / gitlab-ctl / DB & BGM 遷移）
    │   ├── function_check.yml        # C.3 Function Check（chieh Git 操作 + Token API 驗證）
    │   └── site.yml                  # 串接 C.1 → C.2 → C.3
    └── reports/                      # Pre-upgrade + Round 1 ~ Round 5 驗收報告
```

## 流程設計

### A. 一次性前置作業（`ansible/playbooks/setup_once.yml`）
1. 建立非 admin 使用者 `chieh`（透過 `Users::CreateService` 初始化個人 Namespace）
2. 為 `chieh` 建立 Personal Access Token（PAT，scopes: `api`, `read_repository`, `write_repository`）並以 `0600` 權限保存在本機 `.chieh_token`（已列入 `.gitignore`）
3. 以 `chieh` 建立測試專案 `chieh/upgrade-test-project`
4. 以 `chieh` 執行 `git clone` / `add` / `commit` / `push` 添加初始資料 `test-data.txt`

### B. 部署與升版約束
- GitLab CE 採用 [docker-compose.yml](docker-compose.yml) 部署（Nginx 監聽容器內 `80` 埠並映射至主機 `8080`，避開 Puma 預設佔用容器內 `127.0.0.1:8080` 的衝突）
- Ansible 升版時僅使用 `ansible.builtin.replace` 精準修改 `docker-compose.yml` 中的 `image:` 版本號，不動其他設定

### C.1 升版（`ansible/playbooks/upgrade.yml`）
1. 驗證目標參數 `-e gitlab_version=<tag>` 並先確認目標映像存在（停機前防呆，避免拉取失敗造成不必要停機）
2. 執行 `docker compose down` 停止 GitLab，並以 `curl` 確認 HTTP 已停止（`000`）
3. 僅修改 `docker-compose.yml` 的 `image` 版本號
4. 執行 `docker compose up -d` 啟動，並以 `curl` 輪詢等待 `/users/sign_in` 回應 `HTTP 200`
5. 透過 `docker exec` 檢查 `gitlab-ctl status`（0 down）、`gitlab-rake db:migrate:status`（0 down）與 `gitlab-psql` 查詢 `batched_background_migrations`（0 failed）

### C.2 System Check（`ansible/playbooks/system_check.yml`）
1. `docker ps` / `docker inspect`：確認容器 `running` 且 `healthy`
2. `docker exec gitlab-ce gitlab-ctl status`：確認所有 Omnibus 服務皆為 `run`（0 down）
3. `docker exec` 遷移檢查：`db:migrate:status` 為 0 down，且 `batched_background_migrations` 為 0 failed

### C.3 Function Check（`ansible/playbooks/function_check.yml`）
1. 使用 `chieh` 帳號執行 `git clone` → 編輯 `test-data.txt` 寫入唯一標記 → `git commit` → `git push`
2. 使用 `chieh` User Token 呼叫 GitLab Commits API 與 Repository Files Raw API，確認該 commit SHA 與編輯後內容確實寫入 GitLab

## 快速開始

```bash
# 1. 啟動初始版本 GitLab CE
docker compose up -d

# 2. 執行一次性前置作業（建立 chieh、PAT、專案與初始資料）
cd ansible
ansible-playbook playbooks/setup_once.yml

# 3. 執行完整升版與驗收流程（C.1 → C.2 → C.3）
ansible-playbook playbooks/site.yml -e gitlab_version=19.7.0-ce.0

# 亦可單獨執行各階段：
ansible-playbook playbooks/upgrade.yml -e gitlab_version=19.7.0-ce.0
ansible-playbook playbooks/system_check.yml
ansible-playbook playbooks/function_check.yml
```

> 若要針對遠端 SSH 主機執行，請修改 [ansible/inventory/hosts.yml](ansible/inventory/hosts.yml) 與 [ansible/inventory/group_vars/gitlab.yml](ansible/inventory/group_vars/gitlab.yml) 中的路徑與 `gitlab_external_url`。

## 5 輪實測結果（`19.5.11-ce.0 → 19.7.0-ce.0`）

每輪皆從 `19.5.11-ce.0` 冷備份快照還原後執行完整 `C.1 → C.2 → C.3`：

| Round | 模式 | Ansible Recap (`site.yml`) | 耗時 | C.1 升版 | C.2 System Check | C.3 Function Check | 結果 |
|---|---|---|---|---|---|---|---|
| **Round 1** | 邊測邊修定版 | C.2 `ok=17` / C.3 `ok=15` | — | PASS | PASS | PASS (`2a9824bc1c21`) | **PASS** |
| **Round 2** | 無修改 | `ok=48 changed=7 failed=0` | `531s` | PASS | PASS | PASS (`ce5f3c4257cf`) | **PASS** |
| **Round 3** | 無修改 | `ok=48 changed=7 failed=0` | `555s` | PASS | PASS | PASS (`9d09c5f7148c`) | **PASS** |
| **Round 4** | 無修改 | `ok=48 changed=7 failed=0` | `448s` | PASS | PASS | PASS (`207b4679505f`) | **PASS** |
| **Round 5** | 無修改 | `ok=48 changed=7 failed=0` | `438s` | PASS | PASS | PASS (`e6c8ac48afd1`) | **PASS** |

完整驗收報告請見 [`ansible/reports/`](ansible/reports/)。
