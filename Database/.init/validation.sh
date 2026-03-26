#!/usr/bin/env bash
set -euo pipefail
workspace="/home/kavia/workspace-code-generation/Energy-consumption/Database"
cd "$workspace"
[ -f /etc/profile.d/db_env.sh ] && . /etc/profile.d/db_env.sh || true
venv_dir="$workspace/.venv"
if [ -d "$venv_dir" ]; then . "$venv_dir/bin/activate"; fi
# start app in background, capture uvicorn logs
nohup bash -c './start.sh' > /tmp/uvicorn.out 2>&1 &
# give process table a moment
sleep 0.5
# reliably find uvicorn PID launched for this workspace by matching command line and current user
uvicorn_pid=""
# Prefer exact module invocation pattern
uvicorn_pid=$(pgrep -f "python3 -m uvicorn app.main:app" | head -n1 || true)
# fallback to uvicorn command owned by this user and referencing app.main
if [ -z "$uvicorn_pid" ]; then
  uvicorn_pid=$(ps -eo pid,user,cmd | awk -v me="$USER" '$2==me && $0~/uvicorn/ && $0~/app.main/ {print $1; exit}' || true)
fi
# final fallback: any uvicorn process
if [ -z "$uvicorn_pid" ]; then
  uvicorn_pid=$(pgrep -f "uvicorn" | head -n1 || true)
fi
if [ -z "$uvicorn_pid" ]; then
  echo 'Failed to detect uvicorn process; see /tmp/uvicorn.out' >&2
  tail -n 200 /tmp/uvicorn.out || true
  exit 3
fi
# ensure clean termination if script is interrupted
cleanup() {
  kill "$uvicorn_pid" >/dev/null 2>&1 || true
  wait "$uvicorn_pid" 2>/dev/null || true
}
trap cleanup EXIT
# poll /health
max_retries=15
sleep_interval=1
ok=0
for i in $(seq 1 $max_retries); do
  sleep $sleep_interval
  code=$(curl -sS -o /dev/null -w "%{http_code}" http://127.0.0.1:8000/health || true)
  if [ "$code" = "200" ]; then ok=1; break; fi
done
if [ "$ok" -ne 1 ]; then
  echo "health check failed after $max_retries attempts; logs:" >&2
  tail -n 200 /tmp/uvicorn.out || true
  exit 4
fi
# clean shutdown
kill "$uvicorn_pid" || true
wait "$uvicorn_pid" 2>/dev/null || true
trap - EXIT
echo "validation completed"
