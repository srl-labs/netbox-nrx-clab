#!/usr/bin/env bash

# Resolve repo root regardless of where a script is called from
lab_repo_root() {
  local src_dir
  src_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  cd "$src_dir/.." && pwd
}

lab_venv_dir() {
  local root
  root="$(lab_repo_root)"
  echo "${VENV_DIR:-$root/venv}"
}

lab_venv_python() {
  echo "$(lab_venv_dir)/bin/python"
}

lab_require_python() {
  local py_bin="${PYTHON_BIN:-python3}"
  local min_major="${1:-3}"
  local min_minor="${2:-10}"
  local max_major="${1:-3}"
  local max_minor="${2:-13}"

  if ! command -v "$py_bin" >/dev/null 2>&1; then
    echo "Error: '$py_bin' not found. Set PYTHON_BIN=python3.12 (or similar)." >&2
    return 1
  fi

  "$py_bin" - "$min_major" "$min_minor" <<'PY'
import sys

req_major = int(sys.argv[1])
req_minor = int(sys.argv[2])
if sys.version_info < (req_major, req_minor):
    sys.exit(
        f"Unsupported Python {sys.version.split()[0]}; "
        f"require >= {req_major}.{req_minor}."
    )
PY
}

lab_ensure_venv() {
  local req_file="$1"
  local py_bin="${PYTHON_BIN:-python3}"
  local venv_dir
  venv_dir="$(lab_venv_dir)"

  lab_require_python 3 10 || return 1

  if command -v uv >/dev/null 2>&1; then
    echo "--- Creating venv with uv ($py_bin) ---"
    uv venv --seed --python "$py_bin" "$venv_dir" || return 1
    echo "--- Installing requirements from $req_file with uv ---"
    uv pip install --python "$venv_dir/bin/python" -r "$req_file" || return 1
  else
    echo "--- Creating venv with $py_bin ---"
    "$py_bin" -m venv "$venv_dir" || return 1
    echo "--- Installing requirements from $req_file with pip ---"
    "$venv_dir/bin/pip" install --upgrade pip || return 1
    "$venv_dir/bin/pip" install -r "$req_file" || return 1
  fi
}

lab_run_in_venv() {
  local venv_dir
  local py_exe
  venv_dir="$(lab_venv_dir)"
  py_exe="$(lab_venv_python)"

  if [ ! -x "$py_exe" ]; then
    echo "Error: Virtual environment not found at $py_exe. Run the setup script first." >&2
    return 1
  fi

  if command -v uv >/dev/null 2>&1; then
    # --no-sync avoids mutating/re-resolving the venv during runtime steps;
    # set UV_PROJECT_ENVIRONMENT so uv targets the tutorial's venv path explicitly.
    UV_PROJECT_ENVIRONMENT="$venv_dir" uv run --no-sync --python "$py_exe" "$@"
  else
    "$py_exe" "$@"
  fi
}

lab_run_pip() {
  local venv_dir
  local py_exe
  venv_dir="$(lab_venv_dir)"
  py_exe="$(lab_venv_python)"

  if [ ! -x "$py_exe" ]; then
    echo "Error: Virtual environment not found at $py_exe. Run the setup script first." >&2
    return 1
  fi

  if command -v uv >/dev/null 2>&1; then
    uv pip install --python "$py_exe" "$@"
  else
    "$py_exe" -m pip install "$@"
  fi
}
