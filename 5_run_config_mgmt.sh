#!/bin/bash

if [ -n "${BASH_SOURCE[0]:-}" ] && [ "${BASH_SOURCE[0]}" != "$0" ]; then
  echo "Error: Run this script directly (./$(basename "${BASH_SOURCE[0]}")), do not source it." >&2
  return 1
fi

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib"
# shellcheck source=./_common.sh
source "$LIB_DIR/_common.sh" || exit 1

export NB_HOST="http://localhost:8000"
export NB_TOKEN="69205bb494e4c135a5e3f1965dae666eaf1af5d8"

cd config_mgmt
lab_run_in_venv ./configure.py -p clab-SYD1- --commit true
