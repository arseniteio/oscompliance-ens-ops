# Testing

## Checks

`make check` runs yamllint, ansible-lint with the production profile and a syntax check of every playbook. CI runs the same.

## Distributed lab

`inventories/lab-distributed` targets the distributed lab of [wazuh-lab-docker](https://github.com/arseniteio/wazuh-lab-docker): three indexers, a master, a worker, two dashboards and two Linux agents, each a container with systemd, reached with the docker connection. It needs about 40 GB of free disk in the Docker VM.

1. Start the lab and wait for `make status` to pass:

   ```bash
   cd ../wazuh-lab-docker/distributed && make up && make status
   ```

2. Export the lab secrets. The administrator password is `api_password` of `wazuh-wui` in `wazuh-passwords.txt`; choose the two engine passwords.

   ```bash
   read -rs API_ADMIN_PASSWORD && export API_ADMIN_PASSWORD
   read -rs OSC_INDEXER_PASSWORD && export OSC_INDEXER_PASSWORD
   read -rs OSC_WAZUH_API_PASSWORD && export OSC_WAZUH_API_PASSWORD
   ```

3. Run the cycle:

   ```bash
   make lab-preflight lab-deploy lab-verify
   ```

4. Run `make lab-deploy` again: every host must report nothing to install. Then test the change at hand, such as an upgrade from the previous release, a rollback or an uninstall, and return the lab to a clean state with `make reset` in the lab folder.

Keep the controller awake during a run, for example with `caffeinate -i make lab-deploy` on macOS. A suspended Docker VM stops the engine, and `verify.yml` then reports `engine pass` as failed for up to 30 minutes after it resumes.

auditd does not run in the lab containers, so the audit evidences stay not evaluable there, and `install.sh uninstall` exits with an error at its last step.

## Release candidates

To test a release before it is published:

1. In oscompliance-ens-wazuh, run `make dist VERSION=<release>`. `dist/` holds the assets and `SHA256SUMS`.
2. In power-ens-wazuh, run `ci/build-zip.sh <osd>` for each OpenSearch Dashboards version, rename `dist/powerEns-<osd>.zip` to `power-ens-wazuh-<release>-osd-<osd>.zip`, copy `config/deploy-plugin.sh` and `ci/dashboard.Dockerfile` next to it, and write `SHA256SUMS` with `sha256sum`.
3. Lay them out as in [inventory](inventory.md#release-assets-without-internet-access) and run with `osc_artifact_source: local`, `osc_artifact_local_dir` and `osc_allow_untested_release: true`.
