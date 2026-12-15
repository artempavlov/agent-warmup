#!/usr/bin/env bash
set -eu
umask 077

home=${WARMUP_HOME:-$HOME/.agent-warmup}
mkdir -p "$home"
if [[ ! -e "$home/config.toml" ]]; then
  cp /usr/local/share/agent-warmup/config.toml "$home/config.toml"
  agent-warmup detect --apply
fi

echo 'agent-warmup: checking every 15 minutes'
while true; do
  if ! agent-warmup tick; then
    echo 'agent-warmup: tick failed; will retry on the next tick' >&2
  fi
  sleep "$((900 - $(date +%s) % 900))"
done
