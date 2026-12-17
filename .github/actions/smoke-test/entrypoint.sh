#!/bin/sh
set -eu

URL="$1"
EXPECTED="$2"
RETRIES="${3:-12}"
DELAY="${4:-5}"

i=1
while [ "$i" -le "$RETRIES" ]; do
  BODY=$(curl -sS -m 5 -w "\n%{http_code}" "$URL" || true)
  CODE=$(printf "%s\n" "$BODY" | tail -n 1)
  CONTENT=$(printf "%s\n" "$BODY" | sed '$d')

  if [ "$CODE" = "200" ] && printf "%s" "$CONTENT" | grep -q "$EXPECTED"; then
    echo "Smoke test OK ($CODE) - version '$EXPECTED' détectée sur $URL"
    exit 0
  fi

  echo "Tentative $i/$RETRIES : HTTP $CODE (version attendue: $EXPECTED) - nouvel essai dans ${DELAY}s..."
  i=$((i + 1))
  sleep "$DELAY"
done

echo "ERREUR : Smoke test échoué sur $URL (attendu HTTP 200 + '$EXPECTED')"
exit 1
