VENV ?= .venv
BIN := $(VENV)/bin
PLAYBOOKS := $(wildcard playbooks/*.yml)

.PHONY: setup lint syntax check lab-preflight lab-deploy lab-verify

setup:
	python3 -m venv $(VENV)
	$(BIN)/pip install -q -r requirements-dev.txt
	$(BIN)/ansible-galaxy collection install -r requirements.yml -p collections

lint:
	$(BIN)/yamllint -s .
	$(BIN)/ansible-lint

syntax:
	@for playbook in $(PLAYBOOKS); do \
		$(BIN)/ansible-playbook -i inventories/example/hosts.yml --syntax-check $$playbook >/dev/null 2>&1 || exit 1; \
		echo "syntax ok: $$playbook"; \
	done

check: lint syntax

lab-preflight:
	$(BIN)/ansible-playbook -i inventories/lab-distributed/hosts.yml playbooks/preflight.yml

lab-deploy:
	$(BIN)/ansible-playbook -i inventories/lab-distributed/hosts.yml playbooks/deploy.yml

lab-verify:
	$(BIN)/ansible-playbook -i inventories/lab-distributed/hosts.yml playbooks/verify.yml
