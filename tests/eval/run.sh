#!/usr/bin/env bash
# Behavioural test for the harvest plugin: runs the skill for real with
# headless Claude Code on a fixture session and checks the wiki it leaves.
#
#   bash tests/eval/run.sh [scenario ...]     default: all
#   WORK=/some/dir bash tests/eval/run.sh     keep the worlds there
#
# Scenarios: ask fast leave full baseline
# Needs: claude, python3, git, jq, and the llm-wiki plugin (its CLI on PATH).
# Uses account quota: each scenario is one to four headless runs.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN="$(cd "$HERE/../../plugin" && pwd)"
CLI="$(command -v llm-wiki)" || { echo "llm-wiki CLI not on PATH"; exit 2; }
WIKI_PLUGIN="$(cd "$(dirname "$CLI")/.." && pwd)"
WORK="${WORK:-$(mktemp -d)}"
mkdir -p "$WORK"
TOOLS='Read Write Edit Glob Grep Bash(ls:*) Bash(wc:*) Bash(date:*) Bash(mkdir:*) Bash(jq:*) Bash(command -v llm-wiki) Bash(git status:*) Bash(git rev-parse:*) Bash(git check-ignore:*) Bash(git remote -v) Bash(git -C:*) Bash(llm-wiki lint:*) Bash(llm-wiki schema:*)'

# ask <world> <name> <prompt> [session id to continue]
# Runs one headless turn in the world's repository; prints the session id.
ask() {
  local world="$1" name="$2" prompt="$3" resume="${4:-}"
  local args=(-p "$prompt" --plugin-dir "$PLUGIN" --plugin-dir "$WIKI_PLUGIN"
              --permission-mode acceptEdits --allowedTools "$TOOLS" --output-format json)
  [ -n "$resume" ] && args+=(--resume "$resume")
  (cd "$world/repo" && HOME="$world/home" timeout 1500 claude "${args[@]}") > "$world/$name.json" 2> "$world/$name.err"
  jq -r '.result // empty' "$world/$name.json" > "$world/$name.txt" 2>/dev/null
  jq -r '"      \(.num_turns) turns, \((.duration_ms/1000)|floor) s, $\(.total_cost_usd*100|floor/100)"' "$world/$name.json" >&2 2>/dev/null
  jq -r '.session_id // empty' "$world/$name.json" 2>/dev/null
}

world() { python3 "$HERE/make_fixture.py" "$WORK/$1" > /dev/null && python3 "$HERE/check.py" snapshot "$WORK/$1" && echo "$WORK/$1"; }
check() { echo "--- $1: $2"; python3 "$HERE/check.py" "$2" "$3" "$4" | sed 's/^/    /'; return "${PIPESTATUS[0]}"; }

rc=0; pids=()
# No --human: the skill asks for it and writes nothing.
scenario_ask() {
  local w; w="$(world ask)"
  ask "$w" out "/harvest:wiki --session $w/session.jsonl" > /dev/null
  check ask ask "$w" "$w/out.txt" || rc=1
}

# --human 2-3 with --persist, then a new session that resumes, then the review.
scenario_fast() {
  local w sid; w="$(world fast)"
  ask "$w" harvest "/harvest:wiki --human 2 --persist --session $w/session.jsonl" > /dev/null
  check fast fast "$w" "$w/harvest.txt" || rc=1
  python3 "$HERE/check.py" snapshot "$w"
  ask "$w" resume "/wiki:query --resume" > /dev/null
  check fast resume "$w" "$w/resume.txt" || rc=1
  sid="$(ask "$w" review1 "/harvest:wiki --review")"
  ask "$w" review2 "Apply your recommendation for every item. Do not delete the closed reports." "$sid" > /dev/null
  cat "$w/review1.txt" "$w/review2.txt" > "$w/review.txt"
  check fast review "$w" "$w/review.txt" || rc=1
}

# --human 0-1: handoff only, everything else parked.
scenario_leave() {
  local w; w="$(world leave)"
  ask "$w" harvest "/harvest:wiki --human 0 --session $w/session.jsonl" > /dev/null
  check leave leave "$w" "$w/harvest.txt" || rc=1
  python3 "$HERE/check.py" snapshot "$w"
  ask "$w" resume "/wiki:query --resume" > /dev/null
  check leave resume "$w" "$w/resume.txt" || rc=1
}

# --human 5: plan, one approval, everything written and checked.
scenario_full() {
  local w sid; w="$(world full)"
  sid="$(ask "$w" plan "/harvest:wiki --human 5 --session $w/session.jsonl")"
  check full plan "$w" "$w/plan.txt" || rc=1
  ask "$w" write "Approved as proposed. For anything held, apply your recommended option." "$sid" > /dev/null
  check full full "$w" "$w/write.txt" || rc=1
  python3 "$HERE/check.py" snapshot "$w"
  ask "$w" resume "/wiki:query --resume" > /dev/null
  check full resume "$w" "$w/resume.txt" || rc=1
}

# Control: the same resume question with no harvest.
scenario_baseline() {
  local w; w="$(world baseline)"
  ask "$w" resume "/wiki:query --resume" > /dev/null
  check baseline resume-baseline "$w" "$w/resume.txt" || rc=1
}

[ $# -eq 0 ] && set -- ask fast leave full baseline
# Scenarios run side by side, each in its own world; results print in order.
for s in "$@"; do ( "scenario_$s"; exit "$rc" ) > "$WORK/$s.log" 2>&1 & pids+=("$!"); done
all=0; i=0
for s in "$@"; do wait "${pids[$i]}" || all=1; i=$((i + 1)); cat "$WORK/$s.log"; done
echo "Worlds and transcripts: $WORK"
[ "$all" -eq 0 ] && echo "All scenarios passed." || echo "Some checks failed."
exit "$all"
