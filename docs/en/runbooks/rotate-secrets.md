# Rotate the engine passwords

1. Choose two new passwords as in [secrets](../secrets.md) and provide them as `osc_engine_indexer_password` and `osc_engine_api_password`, with the Wazuh API administrator password.
2. With the operator's approval:

   ```bash
   ansible-playbook -i inventories/prod/hosts.yml playbooks/rotate-secrets.yml
   ```

   It checks the passwords, backs up the engine host, runs `engine-users.sh create` with the new passwords, restarts the engine (recreates its container on Docker) and waits for a clean pass.

3. Update the vault with the new passwords.
