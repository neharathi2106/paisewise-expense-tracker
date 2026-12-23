#!/bin/bash
set -e
cd "$(dirname "$0")/.."
PORT="${PAISEWISE_PORT:-8080}"
command -v clang >/dev/null || { echo "Install Xcode Command Line Tools: xcode-select --install"; exit 1; }
command -v sqlite3 >/dev/null || { echo "SQLite command line tool is required."; exit 1; }
for tool in make curl lsof; do command -v "$tool" >/dev/null || { echo "Required command not found: $tool"; exit 1; }; done
if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  # The earlier plain HTML build used this same port. Replace that known
  # server so this polished project opens; never stop an unrelated service.
  replaced_old_site=0
  while IFS= read -r listener_pid; do
    [[ -n "$listener_pid" ]] || continue
    listener_command="$(ps -p "$listener_pid" -o command= 2>/dev/null || true)"
    if [[ "$listener_command" == *paisewise-web* ]]; then
      echo "Stopping the older plain Paisewise site (PID $listener_pid) on port $PORT..."
      kill "$listener_pid" 2>/dev/null || true
      replaced_old_site=1
    fi
  done < <(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null | sort -u)
  if [[ "$replaced_old_site" == 1 ]]; then
    for i in {1..20}; do
      lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1 || break
      sleep .25
    done
  fi
  if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
    requested_port="$PORT"
    for ((candidate=requested_port+1; candidate<=requested_port+30; candidate++)); do
      if ! lsof -nP -iTCP:"$candidate" -sTCP:LISTEN >/dev/null 2>&1; then
        PORT="$candidate"
        break
      fi
    done
    if [[ "$PORT" == "$requested_port" ]]; then
      echo "Ports $requested_port-$((requested_port+30)) are all busy. Stop one Paisewise server and retry."
      exit 1
    fi
    echo "Port $requested_port is busy; using the next available port $PORT instead."
  fi
fi
make -C backend
mkdir -p database
sqlite3 database/paisewise.db < database/schema.sql
(./backend/paisewise-server "$PORT" > paisewise.log 2>&1 & echo $! > paisewise.pid)
for i in {1..30}; do if curl -fsS "http://localhost:$PORT/api/dashboard" >/dev/null 2>&1; then break; fi; sleep .25; done
if ! curl -fsS "http://localhost:$PORT/api/dashboard" >/dev/null; then echo "Server failed; see paisewise.log"; exit 1; fi
echo "Paisewise is running at http://localhost:$PORT"
if [[ "$(uname)" == Darwin ]] && command -v open >/dev/null; then open -a Safari "http://localhost:$PORT"; fi
