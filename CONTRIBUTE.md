# Contributing Guide

Thank you for contributing! This repository provides a Network Digital Twin setup using **Containerlab**, **NetBox**, and **NetReplica (`nrx`)**. Since lab images and APIs evolve frequently, please follow the guidelines below when updating versions, topologies, or automation scripts.

## Prerequisites

Start by documenting your prerequirment versions in [TESTED.toml](TESTED.toml).

## Upgrading Netbox Version

- Follow the Tutorial until script `2_install_nrx.sh`
- Try to execute `3_deploy_netbox.sh`
- Change the version in `netbox/docker-compose.yml`
- Execute:
  ```bash
  docker compose up -d netbox
  # Checking the logs:
  docker compose logs netbox
  ```
- Validate the docker-compose against: [https://github.com/netbox-community/netbox-docker/blob/release/docker-compose.yml](https://github.com/netbox-community/netbox-docker/blob/release/docker-compose.yml)
- Execute dump_netbox.sh inside netbox dir
- Commit with "chore: Upgrade to <Netbox-Version>"

## Upgrading python packages

If installing from `config_mgmt/requirements.txt` fails:

```bash
uv pip compile config_mgmt/pyproject.toml -o config_mgmt/requirements.txt
```
