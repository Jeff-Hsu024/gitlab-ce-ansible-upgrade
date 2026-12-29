# GitLab CE Ansible 升版與驗證流程（A / B / C.1 / C.2 / C.3）

## 結構說明
- `../docker-compose.yml`：GitLab CE Docker Compose 部署檔，直接寫明 `image: gitlab/gitlab-ce:<version>`（Ansible 升版時僅修改此行版本號）
- `inventory/hosts.yml`：主機清單
- `inventory/group_vars/gitlab.yml`：測試帳號 `chieh`、專案 `upgrade-test-project`、token 路徑與等待參數
- `playbooks/setup_once.yml`：**A. 一次性前置作業**（建立非 admin user `chieh`、建立 PAT 並存至 `.chieh_token`、建立專案、初始 `git clone/add/commit/push`）
- `playbooks/upgrade.yml`：**C.1 升版**（`docker compose down` + `curl` check → 僅修改 `docker-compose.yml` 的 `image` version → `docker compose up -d` + `curl` check → `gitlab-ctl status` 與資料庫/背景遷移確認）
- `playbooks/system_check.yml`：**C.2 System Check**（`docker ps`/`inspect` → `docker exec gitlab-ctl status` → `docker exec` 資料庫與背景遷移狀態檢查）
- `playbooks/function_check.yml`：**C.3 Function Check**（以 `chieh` 執行 `git clone/edit/commit/push` → 以 `chieh` token 呼叫 GitLab API 驗證 commit 與編輯後的檔案內容）
- `playbooks/site.yml`：串接 `C.1 → C.2 → C.3`

## 常用執行指令（於 `/home/antigravity/gitlab-ce/ansible`）

```bash
# A. 一次性前置作業（可重跑，具冪等性）
ansible-playbook playbooks/setup_once.yml

# C.2 單獨執行 System Check
ansible-playbook playbooks/system_check.yml

# C.3 單獨執行 Function Check
ansible-playbook playbooks/function_check.yml

# C.1 單獨執行升版（透過 -e gitlab_version= 傳入目標版本）
ansible-playbook playbooks/upgrade.yml -e gitlab_version=19.6.4-ce.0

# 一次跑完 C.1 升版 -> C.2 System Check -> C.3 Function Check
ansible-playbook playbooks/site.yml -e gitlab_version=19.6.4-ce.0
# 再升級下一版：
ansible-playbook playbooks/site.yml -e gitlab_version=19.7.0-ce.0
```
