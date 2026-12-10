#!/bin/sh
set -eu
bad=$(grep -rl 'package:http' lib/ | grep -vE '^lib/core/api/|_repository\.dart$' || true)
if [ -n "$bad" ]; then printf '%s\n' "$bad"; exit 1; fi
