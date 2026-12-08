# Inventory

The inventory says what each host is. Discovery reads the host and stops the run when the two disagree, so a wrong group never reaches an installer.

## Groups

| Group | Hosts | What the playbooks do there |
|---|---|---|
| `wazuh_master` | The master manager, or the single node. Exactly one. | Rules 119000 to 119008, the `ens` group, the audit of the manager, the engine and its users |
| `wazuh_workers` | Worker managers | Wait for the rules the cluster syncs, then reload them |
| `wazuh_dashboards` | Dashboard nodes | The Power ENS plugin for their OpenSearch Dashboards version |
| `wazuh_indexers` | Indexer nodes | Nothing. List them to see them in reports |
| `wazuh_docker` | The host of the official single-node compose. Replaces the three groups above | Rules, group, engine container and dashboard image |
| `ens_agents_linux` | Audited Linux machines | The OSCompliance agent |
| `ens_agents_windows` | Audited Windows machines | The OSCompliance agent for Windows |

A host with several Wazuh roles goes in each of its groups. An all-in-one server is in `wazuh_master` and `wazuh_dashboards`. A manager is never in `ens_agents_linux`: the master audits itself, and workers are not audited.

Discovery fails when:

- a host in `wazuh_master` has no manager or is a cluster worker;
- a host in `wazuh_workers` is not an enabled cluster worker;
- a host in `wazuh_dashboards` has no `/usr/share/wazuh-dashboard`;
- a host in `ens_agents_linux` has no enrolled Wazuh agent, or is a manager;
- a manager runs a Wazuh version outside `osc_wazuh_versions`;
- a dashboard runs an OpenSearch Dashboards version that does not match its Wazuh app (`osc_osd_for_wazuh`);
- the inventory has no engine host, or more than one.

## Host variables

| Variable | Use |
|---|---|
| `osc_wazuh_node_name` | Name of a worker in `cluster_control -l` when it differs from the inventory name. The worker play waits for that name |
| `ansible_host`, `ansible_user` | Standard Ansible connection settings |

## Docker

Set `osc_docker_dir` to the folder of `docker-compose.yml` and `osc_docker_project` to the project name shown by `docker compose ls`. The playbooks expect the service names, volume and certificate folder of the official compose file: `wazuh.manager`, `wazuh.indexer`, `wazuh.dashboard`, `wazuh_api_configuration` and `config/wazuh_indexer_ssl_certs`. Ports 9200 and 55000 must be published on the host.

The playbooks add `docker-compose.override.yml` next to your compose file. If an override already exists and does not define `oscompliance.engine`, preflight stops: merge the services of `wazuh/docker-compose.override.yml` from the release by hand. An override that defines it but differs from the release is left as it is, with a warning.

## Windows

Windows machines need an enrolled Wazuh agent in `C:\Program Files (x86)\ossec-agent`, 64-bit Windows and PowerShell 5.1. The example uses WinRM over HTTPS with NTLM; Kerberos and OpenSSH work as well. `pywinrm` is in `requirements-dev.txt`.

## Release assets without Internet access

Set `osc_artifact_source: local` and `osc_artifact_local_dir` to a folder with this layout, copied from the two GitHub releases:

```text
<dir>/oscompliance-ens-wazuh/SHA256SUMS
<dir>/oscompliance-ens-wazuh/oscompliance-ens-wazuh-<release>-linux-amd64.tar.gz
<dir>/oscompliance-ens-wazuh/oscompliance-ens-wazuh-<release>-windows-amd64.zip
<dir>/power-ens-wazuh/SHA256SUMS
<dir>/power-ens-wazuh/power-ens-wazuh-<release>-osd-2.19.6.zip
<dir>/power-ens-wazuh/deploy-plugin.sh
<dir>/power-ens-wazuh/dashboard.Dockerfile
```

Only the assets the inventory needs must be present. Each one is checked against its `SHA256SUMS`. The same layout serves release candidates built with `make dist` in each repository.
