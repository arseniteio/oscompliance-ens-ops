# Uninstall

1. Confirm with the operator in writing. The run removes the engine and its users, the plugin, the rules and the agents.
2. Run:

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/uninstall.yml -e osc_confirm_uninstall=yes
   ```

   It backs up every host, then removes from the audited machines, the dashboards, the workers and the engine host, in that order. The Wazuh API administrator password is needed on the engine host.

## What stays

- The indices `oscompliance-verdicts`, `oscompliance-identity-history`, `oscompliance-config-history`, `oscompliance-host-profile`, `wazuh-ens-configuration` and `wazuh-ens-exclusions`. Delete them only with the operator's approval.
- The `ens` group and the groups the engine created (`ens-excluir-*`, `ens-perfil-*`), with their members.
- The `power_ens_admin` role and its mapping in the indexer.
- On Windows, the SACL entries on watched paths, and `C:\ProgramData\oscompliance` unless `osc_uninstall_purge: true`.
- The backups in `/var/backups/oscompliance-ops` and `C:\ProgramData\oscompliance-ops\backups`.

On hosts without a running auditd, `install.sh uninstall` exits with an error at its last step. The role checks what is left on the host instead, and reports the exit code.
