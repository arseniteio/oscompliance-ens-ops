# oscompliance-ens-ops

Ansible playbooks that install, upgrade, verify, diagnose and remove OSCompliance ENS and Power ENS on an existing Wazuh 4.14 deployment. Operators and AI agents run them against the operator's own inventory.

## Commands
- Check the repository: `make check`
- Read-only: `playbooks/preflight.yml`, `playbooks/verify.yml`, `playbooks/diagnostics.yml`, and any playbook with `--check --diff`
- Changes: `playbooks/deploy.yml`, `rollback.yml`, `rotate-secrets.yml`, `backup.yml`, `uninstall.yml`
- Always pass the inventory: `ansible-playbook -i <inventory>/hosts.yml playbooks/<name>.yml`

## Operating rules for agents
1. Run read-only playbooks on your own. Run a playbook that changes hosts only after the operator approves that run: show the preflight result, the hosts, the release and what restarts, then wait.
2. Never ask for, print, log or commit a password. Secrets come from Ansible Vault or from environment variables the operator exports. Check that a variable is set without showing it. Never pass `-vvv` or more on a run that holds secrets.
3. Pin `osc_version`. Never resolve the latest release on your own.
4. Never patch the release scripts (`install.sh`, `install.ps1`, `deploy-plugin.sh`, `engine-users.sh`) or the roles to get past a failure. Stop, then report the task, its output and the runbook step you followed.
5. Keep the order of `deploy.yml`: master, workers one at a time, dashboards one at a time, audited machines with a canary first. Never use `--limit` to skip the master in a change of release.
6. Ask before `uninstall.yml`, `rollback.yml`, deleting indices, groups or users, and any run outside the restart window the operator gave. Managers and dashboards restart during an install.
7. After any change, run `verify.yml` and attach its report from `reports/`.
8. On a failure, read `docs/en/runbooks/troubleshooting.md`, apply only what it describes, and run the same playbook again. If it fails again, run `diagnostics.yml` and report.

## Architecture
- `roles/osc_discover` reads what each host is and checks it against its inventory group. Every playbook starts with `playbooks/discover.yml`.
- `roles/osc_release` downloads the release assets to `.cache/` on the controller and checks them against `SHA256SUMS`. Hosts never download.
- `roles/osc_master`, `osc_worker`, `osc_dashboard`, `osc_agent_linux`, `osc_agent_windows` and `osc_docker` run the installers of the release and gate on health checks.
- `roles/osc_common` holds the defaults (`defaults/main.yml` is the variable reference) and shared tasks.

## Project rules
- Code, comments and docs in English. Docs change in `docs/en` and `README.md`; `README.es.md` follows.
- Every task uses fully qualified module names and passes `make check`.
- A new behaviour is tested against the lab in `inventories/lab-distributed` before it is merged.
- Gaps in the product repositories go to `docs/upstream-gaps.md`, not into workarounds that hide them.
