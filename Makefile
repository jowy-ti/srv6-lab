#   make setup     one-time bootstrap (OS packages, .venv, sudoers rule)
#   make check     parse/validate a topology (default: topologies/srv6.yaml;
#                  pass another file with ARGS=<file>)
#   make test      run the controller unit tests (no root, no network)
#   make srctl     run the controller CLI: make srctl ARGS="status"
#   make smoke     run the controller smoke driver in the live lab (root)
#   make run       start the lab; ARGS=<topology> picks another YAML file
#   make clean     remove Mininet/FRR leftovers after a crash or Ctrl-C
#   make doctor    preflight checks (FRR, seg6, sudoers, imports)

REPO_ROOT := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
VENV := $(REPO_ROOT)/.venv
VENV_PYTHON := $(VENV)/bin/python
ENTRYPOINT := $(REPO_ROOT)/src/net_topology_yaml.py

.PHONY: help setup deps check test srctl smoke run clean doctor

help:
	@sed -n '2,11p' $(MAKEFILE_LIST) | sed 's/^# \{0,1\}//'

setup:
	./scripts/setup.sh

deps:
	$(VENV_PYTHON) -m pip install -r requirements-dev.txt

check:
	$(VENV_PYTHON) $(ENTRYPOINT) --check $(ARGS)

test:
	$(VENV_PYTHON) -m pytest tests -q

srctl:
	./scripts/srctl.sh $(ARGS)

smoke:
	sudo $(VENV_PYTHON) $(ENTRYPOINT) < $(REPO_ROOT)/scripts/controller-smoke.txt

run:
	sudo $(VENV_PYTHON) $(ENTRYPOINT) $(ARGS)

clean:
	sudo $(VENV_PYTHON) -m ipmininet.clean

doctor:
	./scripts/doctor.sh
