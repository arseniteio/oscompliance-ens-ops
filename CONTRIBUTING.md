# Contributing

## Before you start

Open an issue before a large change. Small fixes can go straight to a pull request. Report security vulnerabilities privately to devqs@quersystem.com, not in an issue.

## Setup and checks

```bash
make setup
make check
```

`make check` runs yamllint, ansible-lint with the production profile and a syntax check of every playbook.

## Changes

- Every task has a name, uses fully qualified module names and is idempotent. Read-only tasks set `changed_when: false` and `check_mode: false`.
- Shared variables start with `osc_` and have their default, with a comment, in `roles/osc_common/defaults/main.yml`.
- Secrets never reach a command line, the task environment or task output. Use `run_installer.yml` or `indexer_query.yml` of `osc_common`, and `no_log: true`.
- Run the release scripts; do not reimplement their steps. A gap in a product repository goes to `docs/upstream-gaps.md`.
- Test against the distributed lab as in [docs/en/testing.md](docs/en/testing.md). A change to a role states in the pull request which playbooks were run there.
- Documentation changes go to `docs/en` and both READMEs.

## Commits

[Conventional Commits](https://www.conventionalcommits.org/) with a scope, one line of at most 72 characters, imperative and lowercase:

```text
fix(verify): read the group members of the configured group
```

## License

The project is licensed under AGPL-3.0-only. Before your first pull request is merged, sign the Quer System Informática contributor license agreement. Ask for it at devqs@quersystem.com.
