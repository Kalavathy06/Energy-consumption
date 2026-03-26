#!/usr/bin/env bash
set -euo pipefail
# Minimal FastAPI scaffold for authoritative workspace
workspace="/home/kavia/workspace-code-generation/Energy-consumption/Database"
mkdir -p "$workspace/app" && cd "$workspace"
ts=$(date +%s)
backup_if_exists(){ [ -f "$1" ] && mv -f "$1" "$1.bak.$ts"; }
backup_if_exists requirements.txt
cat > requirements.txt <<'REQ'
fastapi==0.100.0
uvicorn==0.22.0
pytest==7.4.0
requests==2.31.0
# DB client selected at install-time by DB_TYPE: psycopg2-binary==2.9.7 OR pymongo==4.4.0
REQ
backup_if_exists app/main.py
cat > app/main.py <<'PY'
from fastapi import FastAPI
import os
app = FastAPI()
@app.get('/health')
def health():
    return {"status": "ok"}

def get_db_uri():
    return {
        'host': os.getenv('DB_HOST',''),
        'port': os.getenv('DB_PORT',''),
        'user': os.getenv('DB_USER',''),
        'db': os.getenv('DB_NAME','')
    }
PY
backup_if_exists start.sh
cat > start.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
workspace="/home/kavia/workspace-code-generation/Energy-consumption/Database"
cd "$workspace"
[ -f /etc/profile.d/db_env.sh ] && . /etc/profile.d/db_env.sh || true
# exec so PID corresponds to uvicorn process
exec python3 -m uvicorn app.main:app --host 0.0.0.0 --port 8000
SH
chmod +x start.sh
