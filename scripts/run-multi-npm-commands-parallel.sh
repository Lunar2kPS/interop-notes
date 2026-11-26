#!/bin/bash

cd ./subfolder || exit 1
pids=()
cleaning=0

# NOTE: npm "scripts" spawn node / PowerShell / Maven / Java subprocesses that do not die with the wrapper PID.
# taskkill /T kills the Windows process tree.
# On Unix, we fallback to signaling the process group, then escalate after a short wait.
stopTree() {
  local pid="$1"
  [[ -n "$pid" ]] || return 0
  if command -v taskkill >/dev/null 2>&1; then
    taskkill //F //T //PID "$pid" >/dev/null 2>&1 || true
    return
  fi
  kill -INT -- "-$pid" 2>/dev/null || kill -INT "$pid" 2>/dev/null || true
  local n=0
  while kill -0 "$pid" 2>/dev/null && [[ $n -lt 16 ]]; do
    sleep 0.5
    n=$((n + 1))
  done
  if kill -0 "$pid" 2>/dev/null; then
    kill -KILL -- "-$pid" 2>/dev/null || kill -KILL "$pid" 2>/dev/null || true
  fi
}

cleanup() {
  local status="${1:-0}"
  if [[ "$cleaning" -eq 1 ]]; then
    return
  fi
  cleaning=1
  trap - INT TERM EXIT
  local pid
  for pid in "${pids[@]}"; do
    stopTree "$pid"
  done
  for pid in "${pids[@]}"; do
    wait "$pid" 2>/dev/null || true
  done
  exit "$status"
}

# NOTE: A common shell convention is that a process interrupted by a signal N exits with status 128 + N. SIGINT is signal 2, so 128 + 2 = 130.
trap 'cleanup 130' INT
trap 'cleanup 143' TERM
trap 'cleanup 0' EXIT

npm run commandA &
pids+=("$!")
pidA=$!

npm run commandB &
pids+=("$!")
pidB=$!

# First child to exit stops the other and becomes this launcher's exit status.
while true; do
  if ! kill -0 "$pidA" 2>/dev/null; then
    wait "$pidA"
    cleanup $?
  fi
  if ! kill -0 "$pidB" 2>/dev/null; then
    wait "$pidB"
    cleanup $?
  fi
  sleep 0.5
done
