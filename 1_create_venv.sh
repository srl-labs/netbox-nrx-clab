#!/usr/bin/env bash

# Prevent accidental sourcing of top-level entry scripts
if [ -n "${BASH_SOURCE[0]:-}" ] && [ "${BASH_SOURCE[0]}" != "$0" ]; then
  echo "Error: Run this script directly (./$(basename "${BASH_SOURCE[0]}")), do not source it." >&2
  return 1
fi

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib"
# shellcheck source=./_common.sh
source "$LIB_DIR/_common.sh" || exit 1

ROOT="$(lab_repo_root)"
lab_ensure_venv "$ROOT/config_mgmt/requirements.txt" || exit 1

echo "Done. Activate manually with: source $(lab_venv_dir)/bin/activate"
