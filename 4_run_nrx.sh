#!/bin/bash

if [ -n "${BASH_SOURCE[0]:-}" ] && [ "${BASH_SOURCE[0]}" != "$0" ]; then
  echo "Error: Run this script directly (./$(basename "${BASH_SOURCE[0]}")), do not source it." >&2
  return 1
fi

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib"
# shellcheck source=./_common.sh
source "$LIB_DIR/_common.sh" || exit 1

lab_run_in_venv python ./nrx/nrx -c ./nrx.conf -o clab -D ./
