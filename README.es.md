# OSCompliance ENS operations

[English version](README.md)

Playbooks de Ansible para instalar, actualizar, verificar, diagnosticar y desinstalar [OSCompliance ENS](https://github.com/arseniteio/oscompliance-ens-wazuh) y [Power ENS](https://github.com/arseniteio/power-ens-wazuh) sobre un despliegue de Wazuh existente. Ejecutan los instaladores publicados con cada versión, en un orden fijo, con una copia de seguridad antes de cada cambio y una comprobación de salud después de cada host. Los agentes de IA pueden operarlos con las reglas de [AGENTS.md](AGENTS.md).

## Requisitos

- Controlador: Linux o macOS con Python 3.10 o posterior y acceso a GitHub, o una copia local de los ficheros de la versión.
- Wazuh 4.14.7, 4.14.8 o 4.14.9, instalado desde paquetes (todo en uno o distribuido) o con el compose oficial single-node de Docker.
- Hosts Linux accesibles por SSH con sudo y Python 3. Máquinas Windows accesibles por WinRM u OpenSSH, con PowerShell 5.1.
- Los activos auditados tienen un agente de Wazuh registrado.

## Instalación

```bash
git clone https://github.com/arseniteio/oscompliance-ens-ops.git
cd oscompliance-ens-ops
make setup
. .venv/bin/activate
```

`make setup` crea `.venv` con Ansible y los linters, e instala las colecciones de `requirements.yml` en `collections/`.

## Uso

Copia el inventario de ejemplo y describe tu despliegue:

```bash
cp -r inventories/example inventories/prod
$EDITOR inventories/prod/hosts.yml inventories/prod/group_vars/all.yml
```

Guarda los secretos en Ansible Vault (`group_vars/vault.yml.example`) o expórtalos en la shell:

```bash
read -rs API_ADMIN_PASSWORD && export API_ADMIN_PASSWORD
read -rs OSC_INDEXER_PASSWORD && export OSC_INDEXER_PASSWORD
read -rs OSC_WAZUH_API_PASSWORD && export OSC_WAZUH_API_PASSWORD
```

Comprueba el despliegue, instala y verifica:

```bash
ansible-playbook -i inventories/prod/hosts.yml playbooks/preflight.yml
ansible-playbook -i inventories/prod/hosts.yml playbooks/deploy.yml
ansible-playbook -i inventories/prod/hosts.yml playbooks/verify.yml
```

Para actualizar, cambia `osc_version` y vuelve a ejecutar `deploy.yml`. Los hosts que ya tienen esa versión no se tocan.

| Playbook | Cambia hosts | Uso |
|---|---|---|
| `preflight.yml` | No | Comprueba roles, versiones, herramientas, conectividad y secretos |
| `deploy.yml` | Sí | Instala o actualiza a `osc_version` y después ejecuta `verify.yml` |
| `verify.yml` | No | Comprueba cada host y escribe `reports/verify-<hora>.json` |
| `diagnostics.yml` | No | Recoge logs y estados en `diagnostics/` para soporte |
| `backup.yml` | Sí | Guarda los ficheros que cambian los instaladores y la configuración ENS |
| `rollback.yml` | Sí | Reinstala una versión anterior: `-e osc_rollback_to=<versión>` |
| `rotate-secrets.yml` | Sí | Cambia las contraseñas de los usuarios del motor |
| `uninstall.yml` | Sí | Lo quita todo en orden inverso: `-e osc_confirm_uninstall=yes` |

Los procedimientos paso a paso están en [docs/en/runbooks](docs/en/runbooks).

## Configuración

Todas las variables, con su valor por defecto, están en `roles/osc_common/defaults/main.yml`. Las que ajustan casi todos los despliegues:

| Variable | Por defecto | Significado |
|---|---|---|
| `osc_version` | ninguno | Versión que se instala, como `2.1.0` |
| `osc_artifact_source` | `github` | `github`, o `local` con `osc_artifact_local_dir` |
| `osc_agent_group` | `ens` | Grupo de Wazuh al que se unen los activos auditados |
| `osc_agent_batch` | `20%` | Activos auditados por tanda después del primero |
| `osc_indexer_urls`, `osc_indexer_ca` | de Filebeat | Indexers en los que escribe el motor |
| `osc_require_auditd` | `false` | Fallar en lugar de avisar si auditd no está activo |
| `osc_docker_dir`, `osc_docker_project` | ninguno | Solo para despliegues con Docker |

Los grupos del inventario, los secretos y Docker se describen en [docs/en/inventory.md](docs/en/inventory.md) y [docs/en/secrets.md](docs/en/secrets.md).

## Desarrollo

```bash
make check
```

Ejecuta yamllint, ansible-lint con el perfil production y una comprobación de sintaxis de cada playbook. Prueba los cambios en el laboratorio distribuido como se describe en [docs/en/testing.md](docs/en/testing.md).

## Licencia

Copyright (c) 2026 Quer System Informática.

OSCompliance ENS operations se distribuye bajo la GNU Affero General Public License versión 3 (AGPL-3.0-only). Consulta [LICENSE](LICENSE).
