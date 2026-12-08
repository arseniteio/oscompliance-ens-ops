# Support request

1. Run diagnostics. It does not stop on a broken host and does not need `osc_version`:

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/diagnostics.yml
   ```

2. It writes one archive per host to `diagnostics/`. Each holds the service states, the last log lines of the engine, the manager, the dashboard and the agent, the OSCompliance blocks of `ossec.conf`, the group configuration, the last facts and what discovery found. It never copies `engine.env`, `client.keys`, certificates or keys.
3. The archives still hold host names, user names, IP addresses and log lines. The operator reviews them before sending them out.
4. Attach the last verify report from `reports/` and the output of the failed run.
