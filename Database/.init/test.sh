#!/usr/bin/env bash
set -euo pipefail
workspace="/home/kavia/workspace-code-generation/Energy-consumption/Database"
cd "$workspace"
[ -f /etc/profile.d/db_env.sh ] && . /etc/profile.d/db_env.sh || true
venv_dir="$workspace/.venv"
if [ ! -d "$venv_dir" ]; then echo 'venv missing; run deps step' >&2; exit 2; fi
# shellcheck source=/dev/null
. "$venv_dir/bin/activate"
mkdir -p tests
cat > tests/test_smoke.py <<'PY'
import os
import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health():
    r = client.get('/health')
    assert r.status_code == 200
    assert r.json().get('status') == 'ok'

def test_db_env_present_or_skip():
    host = os.getenv('DB_HOST','')
    if not host:
        pytest.skip('DB_HOST not configured for connectivity test')
    # If DB_HOST is set, attempt to import and call an optional helper to build URI
    # app.main should export a get_db_uri() returning mapping or string; be permissive
    try:
        from app.main import get_db_uri
    except Exception:
        pytest.skip('get_db_uri not available; skip DB connectivity assertion')
    uri = get_db_uri()
    # support dict or str
    if isinstance(uri, dict):
        assert uri.get('host')
    else:
        assert uri
PY
# Small diagnostics for installed packages used by tests
python - <<'PY'
import importlib
for m in ('fastapi','pytest','requests'):
    try:
        mod=importlib.import_module(m)
        print(m, getattr(mod,'__version__', 'unknown'))
    except Exception as e:
        print(m, 'missing')
PY
python -m pytest -q tests
