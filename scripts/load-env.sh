#!/bin/bash

ENV_FILE="$(dirname "${BASH_SOURCE[0]}")/.env"

if [[ -f "$ENV_FILE" ]]; then
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ "$line" =~ ^[[:space:]]*# || "$line" =~ ^[[:space:]]*$ ]] && continue

    if [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
      name="${BASH_REMATCH[1]}"
      value="${BASH_REMATCH[2]}"

      # NOTE: This trims whitespace.
      value="${value%"${value##*[![:space:]]}"}"

      # NOTE: This removes optional surrounding quotes.
      if [[ "$value" =~ ^(\".*\"|\'.*\')$ ]]; then
        value="${value:1:${#value}-2}"
      fi

      export "$name=$value"
    fi
  done < "$ENV_FILE"
fi
