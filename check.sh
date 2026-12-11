#!/usr/bin/env bash
# KHC status check: free, runs on GitHub every 10 minutes. Writes STATUS.md; fails (GitHub emails the owner) when a site is down.
set -u
down=0
now=$(TZ=America/New_York date '+%b %d, %Y %I:%M %p ET')
{
  echo "# KHC System Status"
  echo
  echo "Last check: $now"
  echo
  echo "| System | Status |"
  echo "|---|---|"
} > STATUS.new
while IFS='|' read -r name url must; do
  name=$(echo "$name" | xargs); url=$(echo "$url" | xargs); must=$(echo "${must:-}" | xargs)
  [ -z "$name" ] && continue; [[ "$name" == \#* ]] && continue
  ok=0; code=000
  if [ "$must" = "PORT" ]; then
    host=${url%%:*}; port=${url##*:}
    for try in 1 2 3; do timeout 10 bash -c "</dev/tcp/$host/$port" 2>/dev/null && { ok=1; break; }; sleep 5; done
  else
  for try in 1 2 3; do
    body=$(curl -sSL -k --max-time 25 -A "KHC-Status/1.0" -w '\n%{http_code}' "$url" 2>/dev/null) || body=$'\n000'
    code=$(echo "$body" | tail -n1)
    if [ "$code" != "000" ] && [ "$code" -lt 500 ]; then
      if [ -z "$must" ] || echo "$body" | grep -q "$must"; then ok=1; break; fi
    fi
    sleep 5
  done
  fi
  if [ $ok = 1 ]; then echo "| $name | 🟢 Up |" >> STATUS.new; else echo "| $name | 🔴 DOWN |" >> STATUS.new; down=1; echo "DOWN: $name ($url) code $code"; fi
done < sites.txt
# Commit only when an Up/Down result changed (keeps history clean)
if ! diff <(grep '^| ' STATUS.new) <(grep '^| ' STATUS.md 2>/dev/null) >/dev/null; then mv STATUS.new STATUS.md; echo changed > .changed; else rm STATUS.new; fi
exit $down
