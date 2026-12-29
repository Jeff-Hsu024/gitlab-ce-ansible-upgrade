# GitLab CE Docker Compose + Ansible Upgrade & Verification (`refactor/ansible-roles`)

> **分支說明**：此分支（`refactor/ansible-roles`）將 `main` 的單檔 Playbook 重構為 **4 個模組化 Ansible Role**，消除重複的服務與遷移檢查邏輯，且 **100% 向下相容**原本的所有執行指令。可隨時在 `main`（單檔 Playbook 版）與此分支（Role 模組化版）之間切換對照。

## 整體架構與 Role 關係

```mermaid
flowchart TD
    subgraph INIT["1. 一次性前置作業 (Role: gitlab_setup)"]
        S1["tasks/user.yml: 建立非管理員帳號 chieh"] --> S2["tasks/token.yml: 產生並保存 PAT"]
        S2 --> S3["tasks/project_init.yml: 建立專案並推送初始資料"]
    end

    subgraph SNAP["2. 基準快照備份 (backup_baseline.sh)"]
        B1["docker compose down 冷停機"] --> B2["打包 volumes 與設定檔至 snapshots/"]
        B2 --> B3["docker compose up -d 恢復就緒"]
    end

    subgraph UPGRADE["3. 升版流程 (Role: gitlab_upgrade)"]
        U1["tasks/preflight.yml: 參數驗證 + 映像預檢/預拉"] --> U2["tasks/compose_switch.yml: down+curl → 只改 image → up+curl"]
        U2 --> U3["tasks/verify_post_upgrade.yml: 重用 gitlab_system_check 驗證"]
    end

    subgraph SYSCHK["4. System Check (Role: gitlab_system_check)"]
        C1["tasks/container.yml: docker ps / inspect"] --> C2["tasks/services.yml: gitlab-ctl status (可共用)"]
        C2 --> C3["tasks/migrations.yml: DB & BGM 檢查 (可共用)"]
        C3 --> C4["tasks/report.yml: 輸出報告"]
    end

    subgraph FUNCHK["5. Function Check (Role: gitlab_function_check)"]
        F1["tasks/load_token.yml: 載入 chieh PAT"] --> F2["tasks/git_push.yml: git clone/edit/commit/push"]
        F2 --> F3["tasks/api_verify.yml: GitLab Commits & Files API 驗證"]
        F3 --> F4["tasks/report.yml: 輸出報告"]
    end

    subgraph RESTORE["6. 基準還原重測 (restore_baseline.sh)"]
        R1["還原 snapshots/ volumes 與舊版 Compose"] --> R2["啟動舊版並等待 HTTP 200"]
    end

    INIT --> SNAP
    SNAP --> UPGRADE
    U3 -. "include_role (tasks_from)" .-> C2
    U3 -. "include_role (tasks_from)" .-> C3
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
    ├── ansible.cfg                   # 設定 inventory 與 roles_path = roles
    ├── README.md                     # Ansible Role 架構與指令說明
    ├── inventory/
    │   ├── hosts.yml                 # 目標主機清單（內含遠端 SSH 設定範例）
    │   └── group_vars/
    │       └── gitlab.yml            # 環境覆寫變數（通用預設值下放至各 Role defaults）
    ├── roles/
    │   ├── gitlab_setup/             # 一次性前置作業 Role
    │   │   ├── defaults/main.yml
    │   │   └── tasks/{main,user,token,project_init}.yml
    │   ├── gitlab_upgrade/           # 升版 Role（重用 gitlab_system_check）
    │   │   ├── defaults/main.yml
    │   │   └── tasks/{main,preflight,compose_switch,verify_post_upgrade}.yml
    │   ├── gitlab_system_check/      # 系統與遷移檢查 Role（可被其他 Role 共用）
    │   │   ├── defaults/main.yml
    │   │   └── tasks/{main,container,services,migrations,report}.yml
    │   └── gitlab_function_check/    # 非管理員 Git + API 功能檢查 Role
    │       ├── defaults/main.yml
    │       └── tasks/{main,load_token,git_push,api_verify,report}.yml
    ├── playbooks/                    # 薄入口 Playbooks（向下相容原有所有指令）
    │   ├── setup_once.yml
    │   ├── upgrade.yml
    │   ├── system_check.yml
    │   ├── function_check.yml
    │   └── site.yml
    └── reports/                      # Pre-upgrade + Round 1 ~ Round 5 驗收報告
```

## 與 `main` 分支的差異重點

1. **消除重複檢查邏輯**：`gitlab_upgrade/tasks/verify_post_upgrade.yml` 直接透過 `include_role` 重用 `gitlab_system_check` 的 `services.yml` 與 `migrations.yml`（帶入重試參數），不再維護兩份重複的 `gitlab-ctl` / `db:migrate:status` / `gitlab-psql` 任務。
2. **變數分層清晰**：各 Role 的預設值集中於 `roles/<role>/defaults/main.yml`，`inventory/group_vars/gitlab.yml` 僅保留環境差異覆寫。
3. **細粒度任務拆分**：每個 Role 依職責拆為多個短小的 task 檔（每檔約 25–60 行），易於維護與擴充。
4. **完全向下相容**：以下所有執行指令與 `main` 分支完全一致。

## 快速開始

```bash
# 1. 啟動初始版本 GitLab CE
docker compose up -d

# 2. 執行一次性前置作業（建立 chieh、PAT、專案與初始資料）
cd ansible
ansible-playbook playbooks/setup_once.yml

# 3. 建立基準狀態冷備份快照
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
