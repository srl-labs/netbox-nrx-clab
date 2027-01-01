#!/bin/bash

if [ -n "${BASH_SOURCE[0]:-}" ] && [ "${BASH_SOURCE[0]}" != "$0" ]; then
  echo "Error: Run this script directly (./$(basename "${BASH_SOURCE[0]}")), do not source it." >&2
  return 1
fi

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib"
# shellcheck source=./_common.sh
source "$LIB_DIR/_common.sh" || exit 1

echo "--- Cloning Netreplica ---"
git clone https://github.com/netreplica/nrx.git --recursive

echo "--- Installing requirements ---"
ROOT="$(lab_repo_root)"
lab_run_pip -r ./nrx/requirements.txt || exit 1

