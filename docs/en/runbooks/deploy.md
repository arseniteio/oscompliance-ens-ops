# Install

Installs a release on a Wazuh deployment that has none.

## Before

1. Agree with the operator on the ENS category, the machines to audit and the restart window. Managers and dashboards restart.
2. Write the inventory as in [inventory](../inventory.md) and pin `osc_version`.
3. Provide the four secrets of [secrets](../secrets.md).

## Steps

1. Run preflight and fix every failure. Read the warnings to the operator: a missing auditd or authentication log leaves evidences not evaluable.

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/preflight.yml
   ```

2. Show the operator the plan: hosts per group, release, what restarts. Wait for approval.
3. Install:

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/deploy.yml
   ```

   The run backs up every host, then installs on the master and waits for a clean engine pass, then the workers one at a time, the dashboards one at a time, one audited machine, and the rest in batches of `osc_agent_batch`. Any failure on a server stops the run. A failure in a batch of audited machines stops the following batches.

4. `deploy.yml` ends with `verify.yml`. Right after an install, the checks `in group ens` and `facts indexed` can fail for up to 15 minutes, until the engine adds the machines to the group and their facts arrive. Run `verify.yml` again after 20 minutes.

## After

- Until a configuration is saved in Power ENS, the engine judges with level MEDIO and scope group `ens`. If the category is not MEDIO, an `all_access` user saves it in Power ENS, Configuración, General.
- Low compliance right after the install is expected: controls stay not evaluable by configuration until their parameters are declared.
- Report the release, the hosts and their roles, the verify report and every warning.
