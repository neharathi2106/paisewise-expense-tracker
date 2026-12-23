#!/bin/bash
cd "$(dirname "$0")/.."
PORT="${PAISEWISE_PORT:-8080}"
if [[ -f paisewise.pid ]]; then
  pid=$(cat paisewise.pid)
  if kill -0 "$pid" 2>/dev/null; then kill "$pid"; echo "Paisewise stopped (PID $pid)."; else echo "Paisewise process was already stopped."; fi
  rm -f paisewise.pid
else
  found=0
  for pid in $(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null); do
    command=$(ps -p "$pid" -o command= 2>/dev/null || true)
    if [[ "$command" == *paisewise-server* ]]; then
      kill "$pid"
      echo "Paisewise stopped (PID $pid on port $PORT)."
      found=1
    fi
  done
  if [[ "$found" == 0 ]]; then echo "No Paisewise server found on port $PORT; left other services untouched."; fi
fi
