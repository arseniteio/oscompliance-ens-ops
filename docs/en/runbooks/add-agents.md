# Add audited machines

1. Add the machines to `ens_agents_linux` or `ens_agents_windows`.
2. Run preflight on them and the master:

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/preflight.yml --limit 'wazuh_master:wazuh_docker:web-03:web-04'
   ```

3. With the operator's approval, run `deploy.yml` with the same limit. The engine host stays in the limit; its play finds nothing to change. Without the limit the run also works and leaves the other hosts as they are, but it backs them all up.
4. After 20 minutes, run `verify.yml` without a limit. Each new machine must be `in group ens` and have `facts indexed`.

To audit a machine in a group other than `osc_agent_group`, set `osc_agent_group` on that host. The group must be in the ENS scope of the configuration.
