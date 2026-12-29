# GitLab CE Docker Compose + Ansible Upgrade & Verification

以 **Docker Compose** 部署 GitLab CE，並透過 **Ansible** 自動化執行**升版（僅修改 `docker-compose.yml` 的 `image` 版本號）**、**System Check** 與 **Function Check** 的完整專案與 5 輪實測紀錄。

## 整體架構與流程

```mermaid
flowchart TD
    subgraph INIT["1. 一次性前置作業 (setup_once.yml)"]
        S1["建立非管理員帳號 chieh"] --> S2["產生並保存 PAT (.chieh_token)"]
        S2 --> S3["透過 API 建立測試專案"]
        S3 --> S4["git clone / add / commit / push 初始資料"]
    end

    subgraph SNAP["2. 基準快照備份 (backup_baseline.sh)"]
        B1["docker compose down 冷停機"] --> B2["打包 volumes 與設定檔至 snapshots/"]
        B2 --> B3["docker compose up -d 恢復就緒"]
    end

    subgraph UPGRADE["3. 升版流程 (upgrade.yml)"]
        U0["參數檢查與目標映像預檢/預拉"] --> U1["docker compose down + curl 確認停機 (HTTP 000)"]
        U1 --> U2["僅修改 docker-compose.yml 的 image 版本號"]
        U2 --> U3["docker compose up -d + curl 輪詢等待 HTTP 200"]
        U3 --> U4["確認 gitlab-ctl / db:migrate:status / 背景遷移 (0 failed)"]
    end

    subgraph SYSCHK["4. System Check (system_check.yml)"]
        C1["docker ps / inspect (running & healthy)"] --> C2["docker exec gitlab-ctl status (0 down)"]
        C2 --> C3["docker exec DB 與背景遷移狀態檢查 + 輸出報告"]
    end

    subgraph FUNCHK["5. Function Check (function_check.yml)"]
        F1["以 chieh 執行 git clone / edit / commit / push"] --> F2["以 chieh PAT 呼叫 GitLab Commits & Files API 驗證"]
        F2 --> F3["清理暫存目錄 + 輸出報告"]
    end

    subgraph RESTORE["6. 基準還原重測 (restore_baseline.sh)"]
        R1["從 snapshots/ 還原 volumes 與舊版 Compose"] --> R2["啟動舊版並等待 HTTP 200"]
    end

    INIT --> SNAP
    SNAP --> UPGRADE
    UPGRADE --> SYSCHK
    SYSCHK --> FUNCHK
    FUNCHK -. "多輪重複壓測 / 回復基準" .-> RESTORE
    RESTORE -. "下一輪升版驗證" .-> UPGRADE
```

## 目錄結構

```text
.
├── docker-compose.yml                # GitLab CE Docker Compose（直接指定 image 版本號）
├── .env                              # 環境變數（Port、Hostname、Timezone）
├── scripts/
│   ├── backup_baseline.sh            # 建立一致性冷備份快照（支援自訂快照名稱）
│   └── restore_baseline.sh           # 從冷備份快照還原 GitLab CE 並等待就緒
└── ansible/
    ├── ansible.cfg                   # Ansible 設定（預設載入 inventory/hosts.yml）
    ├── README.md                     # Ansible 指令與變數說明
    ├── inventory/
    │   ├── hosts.yml                 # 目標主機清單（內含遠端 SSH 設定範例）
    │   └── group_vars/
    │       └── gitlab.yml            # 測試帳號、專案、路徑與逾時參數
    ├── playbooks/
    │   ├── setup_once.yml            # 一次性前置作業（建 user / token / project / 初始 push）
    │   ├── upgrade.yml               # 升版（down+curl → 只改 image version → up+curl → 遷移檢查）
    │   ├── system_check.yml          # System Check（容器 / Omnibus 服務 / DB & 背景遷移）
    │   ├── function_check.yml        # Function Check（chieh Git 操作 + Token API 驗證）
    │   └── site.yml                  # 整合入口（依序執行 Upgrade → System Check → Function Check）
    └── reports/                      # Pre-upgrade + Round 1 ~ Round 5 驗收報告
```

## 核心設計重點

- **只改 `docker-compose.yml` 版本號**：升版 Playbook 使用 `ansible.builtin.replace` 精準替換 `image: gitlab/gitlab-ce:<tag>`，不動其他設定；並在停機前先檢查/預拉目標映像，避免因 Registry 錯誤導致不必要停機。
- **輕量背景遷移查詢**：透過 `docker exec gitlab-ce gitlab-psql` 直接查詢 `batched_background_migrations` 資料表（毫秒級回應，避免 `gitlab-rails runner` 耗時啟動與 Sidekiq 搶資源），並支援 `-e gitlab_require_bgm_finished=true` 嚴格模式。
- **非管理員端到端驗證**：透過獨立非 admin 帳號 `chieh` 驗證真實的 Git HTTP 寫入與 GitLab REST API 讀取一致性。
- **可重複壓測的冷備份/還原**：`backup_baseline.sh` 與 `restore_baseline.sh` 皆透過容器 root 權限保留 `volumes/` 的 UID/GID 與檔案權限。

## 快速開始

```bash
# 1. 啟動初始版本 GitLab CE
docker compose up -d

# 2. 執行一次性前置作業（建立 chieh、PAT、專案與初始資料）
cd ansible
ansible-playbook playbooks/setup_once.yml

# 3. 建立基準狀態冷備份快照（預設名稱 baseline-19.5.11，亦可自訂）
cd ..
./scripts/backup_baseline.sh baseline-19.5.11

# 4. 執行完整升版與驗收流程（Upgrade → System Check → Function Check）
cd ansible
ansible-playbook playbooks/site.yml -e gitlab_version=19.7.0-ce.0

# 亦可單獨執行各階段：
ansible-playbook playbooks/upgrade.yml -e gitlab_version=19.7.0-ce.0
ansible-playbook playbooks/system_check.yml
ansible-playbook playbooks/function_check.yml

# 5. 若需回復基準快照進行下一輪測試：
cd ..
./scripts/restore_baseline.sh baseline-19.5.11
```

> 若要針對遠端 SSH 主機執行，請修改 [ansible/inventory/hosts.yml](ansible/inventory/hosts.yml) 與 [ansible/inventory/group_vars/gitlab.yml](ansible/inventory/group_vars/gitlab.yml) 中的路徑與 `gitlab_external_url`。

## 5 輪實測結果（`19.5.11-ce.0 → 19.7.0-ce.0`）

每輪皆從 `19.5.11-ce.0` 冷備份快照還原後執行完整 `Upgrade → System Check → Function Check`：

| Round | 模式 | Ansible Recap (`site.yml`) | 耗時 | Upgrade | System Check | Function Check | 結果 |
|---|---|---|---|---|---|---|---|
| **Round 1** | 邊測邊修定版 | System `ok=17` / Function `ok=15` | — | PASS | PASS | PASS (`2a9824bc1c21`) | **PASS** |
| **Round 2** | 無修改 | `ok=48 changed=7 failed=0` | `531s` | PASS | PASS | PASS (`ce5f3c4257cf`) | **PASS** |
| **Round 3** | 無修改 | `ok=48 changed=7 failed=0` | `555s` | PASS | PASS | PASS (`9d09c5f7148c`) | **PASS** |
| **Round 4** | 無修改 | `ok=48 changed=7 failed=0` | `448s` | PASS | PASS | PASS (`207b4679505f`) | **PASS** |
| **Round 5** | 無修改 | `ok=48 changed=7 failed=0` | `438s` | PASS | PASS | PASS (`e6c8ac48afd1`) | **PASS** |

完整驗收報告請見 [`ansible/reports/`](ansible/reports/)。
