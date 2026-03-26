#!/usr/bin/env bash
set -euo pipefail
workspace="/home/kavia/workspace-code-generation/Energy-consumption/Database"
cd "$workspace"
# Source env template so DB_TYPE can drive client install
[ -f /etc/profile.d/db_env.sh ] && . /etc/profile.d/db_env.sh || true
# Ensure pip exists: try python -m pip --version; if not, try ensurepip, then apt-get as last resort
if ! python3 -m pip --version >/dev/null 2>&1; then
  if python3 -m ensurepip --upgrade >/dev/null 2>&1; then
    true
  else
    sudo apt-get update -q >/dev/null && sudo apt-get install -yq python3-pip python3-venv >/dev/null
    if ! python3 -m pip --version >/dev/null 2>&1; then
      echo "pip not available after attempts; aborting" >&2
      exit 2
    fi
  fi
fi
# Prefer a venv to avoid system-site permission issues
venv_dir="$workspace/.venv"
if [ ! -d "$venv_dir" ]; then
  python3 -m venv "$venv_dir"
fi
# Activate venv for deterministic installs
# shellcheck source=/dev/null
. "$venv_dir/bin/activate"
python -m pip install --upgrade pip >/dev/null
# Install pinned requirements if file exists
if [ -f requirements.txt ]; then
  python -m pip install --disable-pip-version-check --no-input -r requirements.txt >/dev/null || { echo "pip install -r requirements.txt failed" >&2; exit 3; }
fi
# Install DB client per DB_TYPE
case "${DB_TYPE:-}" in
  postgres)
    # Best-effort check for libpq; install libpq-dev if missing to help psycopg2 builds
    if ! ldconfig -p | grep -q libpq >/dev/null 2>&1 && ! dpkg -s libpq-dev >/dev/null 2>&1; then
      sudo apt-get update -q >/dev/null && sudo apt-get install -yq libpq-dev >/dev/null || true
    fi
    python -m pip install --disable-pip-version-check --no-input psycopg2-binary==2.9.7 >/dev/null || { echo 'psycopg2-binary install failed; ensure libpq-dev present (sudo apt-get install -y libpq-dev) and retry' >&2; exit 3; }
    ;;
  mongo)
    python -m pip install --disable-pip-version-check --no-input pymongo==4.4.0 >/dev/null || { echo 'pymongo install failed' >&2; exit 3; }
    ;;
  '')
    echo "DB_TYPE unset: skipping DB client install; set DB_TYPE=postgres|mongo to install client" >&2
    ;;
  *)
    echo "Unsupported DB_TYPE='${DB_TYPE:-}'" >&2
    exit 2
    ;;
esac
# Validate imports and uvicorn alignment; fail fast on missing imports
python - <<'PY'
import sys,subprocess
try:
    import fastapi, pytest, requests
    out = subprocess.check_output([sys.executable,'-m','uvicorn','--version'], stderr=subprocess.STDOUT, text=True)
    print('uvicorn ok:', out.strip())
except Exception as e:
    print('Dependency validation failed:', e, file=sys.stderr)
    sys.exit(4)
PY
