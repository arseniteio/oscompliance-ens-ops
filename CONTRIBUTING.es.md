# Cómo contribuir

## Antes de empezar

Abre una issue antes de un cambio grande. Los arreglos pequeños pueden ir directamente a una pull request. Informa de las vulnerabilidades de seguridad en privado a devqs@quersystem.com, no en una issue.

## Preparación y comprobaciones

```bash
make setup
make check
```

`make check` ejecuta yamllint, ansible-lint con el perfil production y una comprobación de sintaxis de cada playbook.

## Cambios

- Cada tarea tiene nombre, usa nombres de módulo completos y es idempotente. Las tareas de solo lectura ponen `changed_when: false` y `check_mode: false`.
- Las variables compartidas empiezan por `osc_` y tienen su valor por defecto, con un comentario, en `roles/osc_common/defaults/main.yml`.
- Los secretos nunca llegan a una línea de comandos, al entorno de la tarea ni a su salida. Usa `run_installer.yml` o `indexer_query.yml` de `osc_common`, y `no_log: true`.
- Ejecuta los scripts de la versión; no reimplementes sus pasos. Un hueco en un repositorio de producto va a `docs/upstream-gaps.md`.
- Prueba en el laboratorio distribuido como en [docs/en/testing.md](docs/en/testing.md). Un cambio en un rol indica en la pull request qué playbooks se ejecutaron allí.
- Los cambios de documentación van a `docs/en` y a los dos README.

## Commits

[Conventional Commits](https://www.conventionalcommits.org/) con ámbito, en una línea de 72 caracteres como máximo, en imperativo y minúsculas:

```text
fix(verify): read the group members of the configured group
```

## Licencia

El proyecto se distribuye bajo AGPL-3.0-only. Antes de que se fusione tu primera pull request, firma el acuerdo de licencia de contribuidor de Quer System Informática. Pídelo en devqs@quersystem.com.
