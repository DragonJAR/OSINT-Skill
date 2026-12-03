#!/usr/bin/env bash
# check_sources.sh — probe the public endpoints this skill depends on.
#
# The skill treats a source as usable only when it was actually reached, so this
# script turns "is it alive?" into a deterministic, repeatable check instead of
# a memory of a past session.
#
# Verdict per endpoint:
#   ALIVE       2xx / 3xx — reachable
#   BLOCKED     401 / 403 / 429 — host is up (key wall, bot wall, rate limit)
#   FLAKY       5xx — host is up but the origin is failing right now
#   DEAD        404 — the path or the site is gone
#   UNREACHABLE no response (DNS, TLS, timeout) or non-HTTP status
#
# Exit codes: 0 = no DEAD or UNREACHABLE endpoints, 1 = at least one DEAD,
#             2 = usage error or at least one UNREACHABLE endpoint (DEAD wins).
#
# Usage:
#   bash scripts/check_sources.sh            # core endpoints
#   bash scripts/check_sources.sh --relays   # CORS relay chain only
#   bash scripts/check_sources.sh --url URL  # one custom URL
set -uo pipefail

UA='Mozilla/5.0 (X11; Linux x86_64) OSINT-Skill source check'
TIMEOUT=25
PAR=5

CORE_URLS=(
  'https://openinframap.org/'
  'https://globalfishingwatch.org/map'
  'https://hn.algolia.com/api/v1/search?query=osint'
  'https://f5bot.com/'
  'https://whopostedwhat.com/'
  'https://publicwww.com/'
  'https://web-check.as93.net/'
  'https://fastpeoplesearch.com/'
  'https://www.spokeo.com/'
  'https://www.truecaller.com/'
  'https://github.com/adsblol/globe_history_2026'
  'https://samples.adsbexchange.com/traces/2026/11/01/'
  'https://api.github.com/user/1'
  'https://birdnet.cornell.edu/'
  'https://www.ecfr.gov/current/title-14/chapter-I/subchapter-F/part-91/subpart-I/section-91.225'
  'https://query.wikidata.org/sparql?format=json&query=SELECT%20%3Fa%20WHERE%20%7B%20%3Fa%20%3Fb%20%3Fc%20%7D%20LIMIT%201'
  'https://www.wikidata.org/w/api.php?action=wbsearchentities&search=osint&language=en&format=json'
  'https://stat.ripe.net/data/as-overview/data.json?resource=AS15169'
  'https://www.peeringdb.com/api/netixlan?asn=15169'
  'https://datashare.icij.org/'
  'https://app.airframes.io/messages/historical'
  'https://www.capellaspace.com/open-data'
  'https://umbra.space/open-data/'
  'https://nips.nostr.com/50'
  'https://venmo.com/venmo'
  'https://github.com/bellingcat/adsb-history'
  'https://github.com/bellingcat/auto-archiver'
)

RELAY_URLS=(
  'https://cors.eu.org/https://example.com'
  'https://api.allorigins.win/raw?url=https%3A%2F%2Fexample.com'
)

probe() {
  local url="$1" code cls
  code=$(curl -4 -s -o /dev/null -w '%{http_code}' -m "$TIMEOUT" -A "$UA" -L "$url" 2>/dev/null)
  [ -z "$code" ] && code='000'
  case "$code" in
    2*|3*)       cls='ALIVE' ;;
    401|403|429) cls='BLOCKED' ;;
    5*)          cls='FLAKY' ;;
    404)         cls='DEAD' ;;
    *)           cls='UNREACHABLE' ;;
  esac
  printf '%-12s %-4s %s\n' "$cls" "$code" "$url"
}

run_parallel() {
  local tmp url pids=() rc=0 pid
  tmp=$(mktemp -d) || return 2
  trap 'rm -rf "$tmp"' RETURN
  for url in "$@"; do
    probe "$url" >>"$tmp/out" &
    pids+=("$!")
    while [ "$(jobs -rp | wc -l)" -ge "$PAR" ]; do sleep 0.2; done
  done
  for pid in "${pids[@]}"; do
    wait "$pid" || rc=2
  done
  [ "$rc" -eq 0 ] || return "$rc"
  [ -f "$tmp/out" ] || return 2
  local measured
  measured=$(wc -l < "$tmp/out" | tr -d ' ')
  [ "$measured" -eq "$#" ] || return 2
  sort "$tmp/out"
}

MODE='core'
URLS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --relays) MODE='relays' ;;
    --url|--timeout|--par)
      [ $# -ge 2 ] || { echo "missing value for $1" >&2; exit 2; }
      case "$1" in
        --url) MODE='url'; URLS+=("$2") ;;
        --timeout) TIMEOUT="$2" ;;
        --par) PAR="$2" ;;
      esac
      shift ;;
    -h|--help) sed -n '2,25p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

[[ "$TIMEOUT" =~ ^[1-9][0-9]*$ ]] || { echo "--timeout must be a positive integer" >&2; exit 2; }
[[ "$PAR" =~ ^[1-9][0-9]*$ ]] || { echo "--par must be a positive integer" >&2; exit 2; }
if [ "$MODE" = url ]; then
  for url in "${URLS[@]}"; do
    [ -n "$url" ] || { echo "--url must not be empty" >&2; exit 2; }
  done
fi

case "$MODE" in
  relays) URLS=("${RELAY_URLS[@]}") ;;
  core)   URLS=("${CORE_URLS[@]}") ;;
esac

if [ "${#URLS[@]}" -eq 0 ]; then
  echo "nothing to probe" >&2
  exit 2
fi

echo "probing ${#URLS[@]} endpoint(s) with timeout ${TIMEOUT}s, ${PAR} in parallel"
if ! OUT=$(run_parallel "${URLS[@]}"); then
  echo "[WARN] source probe failed or returned incomplete results — check tools/network and retry" >&2
  exit 2
fi
printf '%s\n' "$OUT"

DEAD=$(printf '%s\n' "$OUT" | awk '$1 == "DEAD"' | wc -l | tr -d ' ')
UNREACHABLE=$(printf '%s\n' "$OUT" | awk '$1 == "UNREACHABLE"' | wc -l | tr -d ' ')
BLOCKED=$(printf '%s\n' "$OUT" | awk '$1 == "BLOCKED"' | wc -l | tr -d ' ')

echo
echo "dead=${DEAD} unreachable=${UNREACHABLE} blocked=${BLOCKED}"
if [ "$DEAD" -gt 0 ]; then
  echo "[FAIL] ${DEAD} endpoint(s) are gone — remove them from the skill before shipping"
  exit 1
fi
if [ "$UNREACHABLE" -gt 0 ]; then
  echo "[WARN] ${UNREACHABLE} endpoint(s) unreachable — check network/DNS/TLS and retry before shipping"
  exit 2
fi
echo "[OK] no dead or unreachable endpoints in this batch"
