#!/usr/bin/env bash
# ccagy: drive Antigravity CLI (agy) with the research-method prefix, from a clean cwd.
# Usage: ccagy.sh "your question" [model]
#        ccagy.sh --selftest
#   model defaults to the best Gemini model in `agy models`: a Pro family first, then the
#   newest version, then High effort. Family names change (Pro, Flash, Hydrogen, ...), so any
#   "Gemini <version> <Family> (<effort>)" line counts. Pass a display name to override.
set -euo pipefail

# Model names change often, so pick from the live `agy models` list instead of hardcoding one.
# Reads the list on stdin, prints one display name (or nothing when no Gemini model is listed).
# Sort keys: Pro family first, newest version (sort -V), then effort High > XHigh > Medium > Low.
pick_model() {
  grep -oE 'Gemini [0-9]+(\.[0-9]+)* [A-Za-z][A-Za-z-]*( [A-Za-z][A-Za-z-]*)* \((Low|Medium|High|XHigh)\)' \
    | awk '{
        eff = $NF; gsub(/[()]/, "", eff)
        rank = (eff == "High") ? 3 : (eff == "XHigh") ? 2 : (eff == "Medium") ? 1 : 0
        print ($3 == "Pro" ? 1 : 0) "\t" $2 "\t" rank "\t" $0
      }' \
    | sort -t$'\t' -k1,1nr -k2,2Vr -k3,3nr \
    | sed -n 1p | cut -f4 || true
}

# Feed fixed fake lists to pick_model and compare. Exit 0 when every case passes.
selftest() {
  local fail=0 total=0 got
  check() { # check <name> <expected> <list>
    total=$((total + 1))
    got="$(printf '%s\n' "$3" | pick_model || true)"
    if [ "$got" = "$2" ]; then
      echo "ok   $1"
    else
      echo "FAIL $1: expected [$2], got [$got]"
      fail=$((fail + 1))
    fi
  }
  local hydrogen=$'Gemini 4 Hydrogen (Low)\nGemini 4 Hydrogen (Medium)\nGemini 4 Hydrogen (XHigh)\nGemini 4 Hydrogen (High)'
  check "hydrogen only picks High" "Gemini 4 Hydrogen (High)" "$hydrogen"
  check "real agy models format (slug + tab + name)" "Gemini 4 Hydrogen (High)" \
    $'Fetching available models...\ngemini-4-hydrogen-high\tGemini 4 Hydrogen (High)\ngemini-4-hydrogen-xhigh\tGemini 4 Hydrogen (XHigh)'
  check "newest Pro High beats Flash and older Pro" "Gemini 3.5 Pro (High)" \
    $'Gemini 3.1 Pro (High)\nGemini 3.5 Pro (Low)\nGemini 3.5 Pro (High)\nGemini 3.5 Pro (Medium)\nGemini 3.8 Flash (High)'
  check "older Pro beats newer Flash" "Gemini 3.1 Pro (High)" \
    $'Gemini 3.8 Flash (High)\nGemini 3.1 Pro (High)'
  check "multi-word Pro family beats Flash" "Gemini 3.5 Pro Preview (High)" \
    $'Gemini 3.1 Flash (High)\nGemini 3.5 Pro Preview (High)'
  check "hyphenated family is picked" "Gemini 3.9 Flash-Lite (High)" \
    $'Gemini 3.9 Flash-Lite (Low)\nGemini 3.9 Flash-Lite (High)'
  check "3.10 beats 3.9" "Gemini 3.10 Flash (High)" \
    $'Gemini 3.9 Flash (High)\nGemini 3.10 Flash (High)\nGemini 3.2 Flash (High)'
  check "Pro 3.10 beats Pro 3.9" "Gemini 3.10 Pro (High)" \
    $'Gemini 3.9 Pro (High)\nGemini 3.10 Pro (High)'
  check "Flash only picks newest High" "Gemini 3.8 Flash (High)" \
    $'Gemini 3.8 Flash (Low)\nGemini 3.8 Flash (High)\nGemini 3.7 Flash (High)'
  check "XHigh only still picked" "Gemini 4 Hydrogen (XHigh)" "Gemini 4 Hydrogen (XHigh)"
  check "no High falls back to Medium over Low" "Gemini 4 Hydrogen (Medium)" \
    $'Gemini 4 Hydrogen (Low)\nGemini 4 Hydrogen (Medium)'
  check "no Gemini model returns empty" "" \
    $'Claude Sonnet 4.6 (Thinking)\nGPT-OSS 120B (Medium)'
  check "empty list returns empty" "" ""
  echo "selftest: $((total - fail))/$total passed"
  [ "$fail" -eq 0 ]
}

if [ "${1:-}" = "--selftest" ]; then
  selftest
  exit $?
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="$SCRIPT_DIR/../research-prefix.md"
QUESTION="${1:?usage: ccagy.sh \"question\" [model]}"
MODEL="${2:-$(agy models 2>/dev/null | pick_model || true)}"
[ -n "$MODEL" ] || { echo "no Gemini model found in \`agy models\`; pass a model name" >&2; exit 1; }

# Runnable check: fail loudly if the prefix file is missing rather than sending a bare prompt.
[ -f "$PREFIX" ] || { echo "research-prefix.md not found at $PREFIX" >&2; exit 1; }

# Clean cwd so no project AGENTS.md / rules leak into a pure research query.
cd "$(mktemp -d)"

exec agy -p "$(cat "$PREFIX")

$QUESTION" --model "$MODEL"
