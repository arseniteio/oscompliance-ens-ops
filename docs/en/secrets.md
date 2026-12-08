# Secrets

The playbooks need up to four passwords, all on the engine host.

| Variable | Environment variable | When |
|---|---|---|
| `osc_wazuh_api_admin_password` | `API_ADMIN_PASSWORD` | Every run that changes the engine host. Password of `wazuh-wui` (`API_PASSWORD` in a Docker compose file) |
| `osc_indexer_admin_password` | `INDEXER_ADMIN_PASSWORD` | Only when the master has no `admin.pem` in `osc_indexer_certs_dir` |
| `osc_engine_indexer_password` | `OSC_INDEXER_PASSWORD` | First install and `rotate-secrets.yml`. New password of the engine indexer user |
| `osc_engine_api_password` | `OSC_WAZUH_API_PASSWORD` | First install and `rotate-secrets.yml`. New password of the engine Wazuh API user |

The two engine passwords need 8 to 64 characters with upper and lower case, a digit and a symbol, and no `$`, `&`, quotes, backslashes or spaces. Preflight checks them, and logs in to the Wazuh API with the administrator password, before anything changes.

On a package install the existing passwords are in `wazuh-passwords.txt` inside `wazuh-install-files.tar`.

## Where to keep them

Use one of these, never clear text in the inventory:

- Ansible Vault: copy `group_vars/vault.yml.example` to `vault.yml`, fill it in, run `ansible-vault encrypt vault.yml`, and run playbooks with `--ask-vault-pass` or `--vault-password-file`.
- Environment variables exported in the shell that runs the playbook, with `read -rs` so they stay out of the shell history.

## How they reach the hosts

A secret is written to `/var/lib/oscompliance-ops/run.env`, readable by root only, sourced by the installer and deleted before the installer starts. Secrets never appear on a command line, in the process list or in task output. Indexer queries pass the engine password to curl on stdin.

The engine keeps its own passwords in `/etc/oscompliance/engine.env`, mode 0600, as the release installs it. Backups in `/var/backups/oscompliance-ops` include that file and are readable by root only.
