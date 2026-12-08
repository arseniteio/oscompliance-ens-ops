# Rollback

Reinstalls an earlier release on every host.

1. Find the release to go back to. The marker `/var/lib/oscompliance-ops/release.json` on each host holds `version` and `previous`, and each backup in `/var/backups/oscompliance-ops/<time>-<release>/manifest.json` names the release it saved.
2. Tell the operator that the engine of the earlier release reads the indices the newer one wrote. Release notes say when a release changes index mappings; in that case, ask before going on.
3. With the operator's approval:

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/rollback.yml -e osc_rollback_to=<release>
   ```

   It runs `deploy.yml` with that release and allows the downgrade. On Docker the previous dashboard image is kept as `power-ens/wazuh-dashboard:previous`; the run builds the image of the earlier release.

4. Check the verify report.

## Restoring files by hand

Each backup holds `files.tgz` with absolute paths, the export of the ENS configuration in `wazuh-ens-configuration.json` when the engine could read it, and `manifest.json`. To restore one file:

```bash
tar -xzf /var/backups/oscompliance-ops/<backup>/files.tgz --absolute-names -O <path> > /tmp/restored
```

Compare it before you put it in place. The configuration export holds the `_source` of each document; restore a document with a PUT to `wazuh-ens-configuration/_doc/<id>` from an indexer administrator account, after the operator approves.
