# Troubleshooting

Find the failed task or verify check below. Apply only what the entry says, then run the same playbook again. If it fails again, run `diagnostics.yml` and report.

For symptoms inside the product, such as evidences not evaluable, read the troubleshooting section of `docs/en/operations.md` in oscompliance-ens-wazuh.

## Discovery and preflight

`the inventory says master, but ...`, `the inventory says worker, ...`. The group of the host does not match the host. Read the `<cluster>` section of `ossec.conf` and fix the inventory, not the host.

`runs Wazuh X; supported: ...` or `runs OpenSearch Dashboards ...`. The version is outside the matrix of `osc_wazuh_versions` and `osc_osd_for_wazuh`. Stop: the release does not support it.

`Release X is not in osc_tested_releases`. Test the release in the lab, then set `osc_allow_untested_release: true`.

`has less than N MiB free in /var`. Free space on the host, or ask the operator.

`The Wazuh API refused wazuh-wui`. The administrator password is wrong. Ask the operator to correct the vault or the exported variable.

`The engine passwords ... are needed on the first install`. Export or vault the two new passwords. They are not needed on hosts where `/etc/oscompliance/engine.env` exists.

`Rule IDs 119000 to 119009 are already used`. Another rule file uses the reserved IDs. Stop and report the file: renumbering is the owner's decision.

`No indexer of ... answers`. The master cannot reach the indexers with the CA. Check `output.elasticsearch.hosts` in `/etc/filebeat/filebeat.yml`, or set `osc_indexer_urls` and `osc_indexer_ca`.

`cluster workers missing from wazuh_workers` (warning). A worker of the cluster is not in the inventory, so it would not reload the new rules. Add it, with `osc_wazuh_node_name` if its name differs.

`... is not the OSCompliance one` (Docker). Merge the override by hand as in [inventory](../inventory.md#docker).

## Install

`install.sh did not end with 'Done on this node'`. Read the installer output in the task. Its last line names the cause.

`The engine logged no clean pass`. Read `journalctl -u oscompliance-engine` (or `docker logs <project>-oscompliance.engine-1`). 401 or 403 means a wrong password or a missing permission: run `rotate-secrets.yml`, or `deploy.yml` with `osc_force_reinstall: true` on the master to reapply the roles. A certificate error means a wrong CA: set `osc_indexer_ca`.

`the rules of release X have not arrived from the master`. The cluster has not synced the rules to the worker within `osc_worker_wait_seconds`. Check `cluster_control -l` on the master and the cluster log, then run again.

`Wait until the master lists the worker again` fails. The worker manager did not rejoin the cluster after its restart. Read `/var/ossec/logs/cluster.log` on the worker.

`The dashboard holds Power ENS X, not Y` or the dashboard does not answer. Read the output of `deploy-plugin.sh` in the task. It prints the rollback commands and keeps the previous plugin in `/var/backups/oscompliance-ops/power-ens`.

`Check that the first pass wrote facts` fails on a Linux machine. Run `oscompliance-agent -full` on the machine and read its error. With SELinux enforcing, run `restorecon -R /usr/local/bin/oscompliance-agent /etc/cron.d/oscompliance /var/log/oscompliance`.

`Wait for the first pass to write facts` fails on Windows. Read the history of the task `\OSCompliance\agent-pass` and the Application log, source `oscompliance-agent`.

## Verify checks

| Check | Meaning and action |
|---|---|
| `engine running` | The service or container is down. Read its log |
| `engine pass` | No clean pass with verdicts in the last 30 minutes. Read the engine log |
| `verdicts indexed` | `oscompliance-verdicts` is empty or the engine user cannot read it |
| `rules as on the master` | The worker holds other rules. Run `deploy.yml` |
| `dashboard running`, `dashboard answers` | Read `journalctl -u wazuh-dashboard` |
| `plugin version` | The plugin is missing or on another release. Run `deploy.yml` |
| `agent binary`, `agent schedule` | The agent is not installed. Run `deploy.yml` |
| `recent facts` | No facts for two hours. Check cron (`/etc/cron.d/oscompliance`) or the scheduled tasks, and run the agent by hand |
| `group configuration` | The machine has not received the group configuration. Wait 15 minutes after an install; then check `in group` |
| `in group ens` | The engine has not added the machine. The group must be in the ENS scope, and the engine log line `group requests` says why |
| `facts indexed` | No rule 119001 alert in two hours. Check that the shared `agent.conf` mentions `facts.ndjson`, and run `wazuh-analysisd -t` on the master |
| `release` | The marker names another release. Run `deploy.yml` |
