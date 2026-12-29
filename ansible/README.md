# GitLab CE Ansible 操作手冊（Roles 模組化版本）

本目錄將 GitLab CE 的自動化流程拆分為 4 個職責單一的 Ansible Role，並由 `playbooks/` 作為薄入口統一呼叫（與 `main` 分支指令 100% 相容）。

## Roles 結構說明
- `roles/gitlab_setup`：一次性前置作業（`user.yml`、`token.yml`、`project_init.yml`）
- `roles/gitlab_upgrade`：Docker Compose 升版流程（`preflight.yml`、`compose_switch.yml`、`verify_post_upgrade.yml`，其中升版後驗證直接 `include_role` 重用 `gitlab_system_check`）
- `roles/gitlab_system_check`：系統層級檢查（`container.yml`、`services.yml`、`migrations.yml`、`report.yml`）
- `roles/gitlab_function_check`：端到端功能檢查（`load_token.yml`、`git_push.yml`、`api_verify.yml`、`report.yml`）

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
