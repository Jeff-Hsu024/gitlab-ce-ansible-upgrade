# GitLab CE Ansible 操作手冊

本目錄包含以 Ansible 自動化執行 GitLab CE（Docker Compose 部署）**前置初始化**、**升版**、**系統檢查**與**功能檢查**的所有設定與 Playbook。

## 檔案結構
- `ansible.cfg`：Ansible 設定檔（預設載入 `inventory/hosts.yml`）
- `inventory/hosts.yml`：主機清單（預設操作本機，內含遠端 SSH 主機範例註解）
- `inventory/group_vars/gitlab.yml`：測試帳號 `chieh`、專案 `upgrade-test-project`、Token 路徑與等待逾時參數
- `playbooks/setup_once.yml`：一次性前置作業（建立非管理員帳號 `chieh`、建立 PAT 並存至 `.chieh_token`、建立專案、初始 `git clone/add/commit/push`）
- `playbooks/upgrade.yml`：升版流程（預檢映像 → `docker compose down` + `curl` check → 僅修改 `docker-compose.yml` 的 `image` version → `docker compose up -d` + `curl` check → `gitlab-ctl status` 與資料庫/背景遷移確認）
- `playbooks/system_check.yml`：系統檢查（`docker ps`/`inspect` → `docker exec gitlab-ctl status` → `docker exec` 資料庫與背景遷移狀態檢查，並輸出報告至 `reports/`）
- `playbooks/function_check.yml`：功能檢查（以 `chieh` 執行 `git clone/edit/commit/push` → 以 `chieh` PAT 呼叫 GitLab Commits & Repository Files API 驗證，並輸出報告至 `reports/`）
- `playbooks/site.yml`：整合入口（依序執行 `Upgrade → System Check → Function Check`）

## 常用指令（於 `ansible/` 目錄執行）

```bash
# 1. 語法檢查
ansible-playbook --syntax-check playbooks/*.yml

# 2. 一次性前置作業（具冪等性）
ansible-playbook playbooks/setup_once.yml

# 3. 單獨執行 System Check / Function Check
ansible-playbook playbooks/system_check.yml
ansible-playbook playbooks/function_check.yml

# 4. 單獨執行升版（透過 -e gitlab_version= 傳入目標版號）
ansible-playbook playbooks/upgrade.yml -e gitlab_version=19.7.0-ce.0

# 5. 一鍵執行完整流程：Upgrade -> System Check -> Function Check
ansible-playbook playbooks/site.yml -e gitlab_version=19.7.0-ce.0

# 6. 透過 tags 執行特定階段
ansible-playbook playbooks/site.yml --tags system_check
ansible-playbook playbooks/site.yml --tags function_check

# 7. 嚴格模式：強制等待所有 Batched Background Migrations 全部完成 (active == 0)
ansible-playbook playbooks/site.yml -e gitlab_version=19.7.0-ce.0 -e gitlab_require_bgm_finished=true
```
