# OSCompliance ENS operations

[Versión en español](README.es.md)

Ansible playbooks to install, upgrade, verify, diagnose and remove [OSCompliance ENS](https://github.com/arseniteio/oscompliance-ens-wazuh) and [Power ENS](https://github.com/arseniteio/power-ens-wazuh) on an existing Wazuh deployment. They run the installers published with each release, in a fixed order, with a backup before every change and a health check after every host. AI agents can operate them under the rules in [AGENTS.md](AGENTS.md).

## Requirements

- Controller: Linux or macOS with Python 3.10 or later and Internet access to GitHub, or a local copy of the release assets.
- Wazuh 4.14.7, 4.14.8 or 4.14.9, installed from packages (all-in-one or distributed) or with the official single-node Docker compose.
- Linux hosts reached over SSH with sudo, with Python 3. Windows machines reached over WinRM or OpenSSH, with PowerShell 5.1.
- The audited machines have an enrolled Wazuh agent.

## Install

```bash
git clone https://github.com/arseniteio/oscompliance-ens-ops.git
cd oscompliance-ens-ops
make setup
. .venv/bin/activate
```

`make setup` creates `.venv` with Ansible and the linters, and installs the collections of `requirements.yml` into `collections/`.

## Usage

Copy the example inventory and describe your deployment:

```bash
cp -r inventories/example inventories/prod
$EDITOR inventories/prod/hosts.yml inventories/prod/group_vars/all.yml
```

Provide the secrets in Ansible Vault (`group_vars/vault.yml.example`) or export them in the shell:

```bash
read -rs API_ADMIN_PASSWORD && export API_ADMIN_PASSWORD
read -rs OSC_INDEXER_PASSWORD && export OSC_INDEXER_PASSWORD
read -rs OSC_WAZUH_API_PASSWORD && export OSC_WAZUH_API_PASSWORD
```

Check the deployment, install, then verify:

```bash
ansible-playbook -i inventories/prod/hosts.yml playbooks/preflight.yml
ansible-playbook -i inventories/prod/hosts.yml playbooks/deploy.yml
ansible-playbook -i inventories/prod/hosts.yml playbooks/verify.yml
```

To upgrade, change `osc_version` and run `deploy.yml` again. Hosts already on the release are left as they are.

| Playbook | Changes hosts | Purpose |
|---|---|---|
| `preflight.yml` | No | Checks roles, versions, tools, connectivity and secrets |
| `deploy.yml` | Yes | Installs or upgrades to `osc_version`, then runs `verify.yml` |
| `verify.yml` | No | Checks every host and writes `reports/verify-<time>.json` |
| `diagnostics.yml` | No | Collects logs and states into `diagnostics/` for support |
| `backup.yml` | Yes | Saves the files the installers change and the ENS configuration |
| `rollback.yml` | Yes | Reinstalls an earlier release: `-e osc_rollback_to=<release>` |
| `rotate-secrets.yml` | Yes | Gives the engine users new passwords |
| `uninstall.yml` | Yes | Removes everything in reverse order: `-e osc_confirm_uninstall=yes` |

The step-by-step procedures are in [docs/en/runbooks](docs/en/runbooks).

## Configuration

Every variable, with its default, is in `roles/osc_common/defaults/main.yml`. The ones most deployments set:

| Variable | Default | Meaning |
|---|---|---|
| `osc_version` | none | Release to install, such as `2.1.0` |
| `osc_artifact_source` | `github` | `github`, or `local` with `osc_artifact_local_dir` |
| `osc_agent_group` | `ens` | Wazuh group the audited machines join |
| `osc_agent_batch` | `20%` | Audited machines per batch after the canary |
| `osc_indexer_urls`, `osc_indexer_ca` | from Filebeat | Indexers the engine writes to |
| `osc_require_auditd` | `false` | Fail instead of warn when auditd is not active |
| `osc_docker_dir`, `osc_docker_project` | none | Docker deployments only |

Inventory groups, secrets and Docker are described in [docs/en/inventory.md](docs/en/inventory.md) and [docs/en/secrets.md](docs/en/secrets.md).

## Development

```bash
make check
```

It runs yamllint, ansible-lint with the production profile and a syntax check of every playbook. Test changes against the distributed lab as described in [docs/en/testing.md](docs/en/testing.md).

## License

Copyright (c) 2026 Quer System Informática.

OSCompliance ENS operations is licensed under the GNU Affero General Public License version 3 (AGPL-3.0-only). See [LICENSE](LICENSE).
