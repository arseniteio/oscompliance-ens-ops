# Upgrade

1. Read the release notes of both repositories for the new release. Note any step they ask for, such as removing old audit rules on machines outside the group.
2. If the release is not in `osc_tested_releases`, test it in the lab first ([testing](../testing.md)), then set `osc_allow_untested_release: true` for this run.
3. Set `osc_version` to the new release.
4. Run `preflight.yml`. The engine passwords are not needed: the engine users keep theirs.
5. With the operator's approval, run `deploy.yml`. It backs up every host, upgrades in the same order as an install, and leaves hosts already on the release unchanged.
6. Check the report of the final `verify.yml`.

A Wazuh upgrade is a separate change. Follow the official Wazuh procedure, then run `deploy.yml` with `osc_force_reinstall: true` on the dashboards, because the plugin zip is built for one OpenSearch Dashboards version. On Docker the same variable rebuilds the dashboard image on the new Wazuh version.
