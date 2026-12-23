#!/bin/bash
# Tells this Claude and its person what teammates landed on main. Silent when nothing is new.
#   <hook name>  Claude Code runs it on every prompt, and at most every 30 seconds while Claude works
#   plan         land.sh runs it: changes in PLAN.md this Claude hasn't been shown yet, exit 1 if it is more than tasks
#   wait         runs whenever Claude stops: when main has open tasks this person's Claude can do now,
#                it wakes Claude with the list (exit 2), but not twice for the same list while nobody finishes anything
event=$1
export GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1 GIT_HTTP_LOW_SPEED_TIME=15   # a dead wifi must not hang anything
cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}" || exit 0
dir=$(git rev-parse --absolute-git-dir)/hive; mkdir -p "$dir" || exit 0
me=$(git config user.name)
plan_at() { git show "$1:PLAN.md" 2>/dev/null | tr -d '\r'; }
unticked() { plan_at "$1" | sed 's/^- \[.\] /- /'; }   # ticking a box is not a change of plan
new_in_plan() {
  shown=$(cat "$dir/plan" 2>/dev/null || git merge-base HEAD origin/main)
  git rev-parse origin/main > "$dir/plan"
  [ "$(unticked "$shown")" = "$(unticked origin/main)" ] || diff <(plan_at "$shown") <(plan_at origin/main) | grep '^[<>] .' | head -80
}
ready() {   # what this person's Claude can start now, and what waits for the person ([?]): nothing named in (after A1, B2) still to do
  plan_at "$1" | awk -v me="### $me" '
    { line[NR] = $0 }
    /^- (\[[^xX]\] )?[*]*[A-Z]+[0-9]+/ { match($0, /[A-Z]+[0-9]+/); todo[substr($0, RSTART, RLENGTH)] = 1 }   # a forgotten box is an open box
    END { for (i = 1; i <= NR; i++) { $0 = line[i]
      if (/^#/) mine = index(tolower($0), tolower(me)) == 1 && substr($0, length(me) + 1, 1) !~ /[A-Za-z0-9]/
      if (!mine || !/^- (\[[ ?]\] |[*]*[A-Z]+[0-9]+)/) continue
      blocked = 0
      if (match($0, /\(after [^)]*\)/)) {
        n = split(substr($0, RSTART + 7, RLENGTH - 8), need, /[ ,]+/)
        for (k = 1; k <= n; k++) if (need[k] in todo) blocked = 1 }
      if (!blocked) print } }'
}

if [ "$event" = plan ]; then
  new_in_plan; agreed() { plan_at "$1" | sed '/^## Tasks/,$d'; }
  [ "$(agreed "$shown")" = "$(agreed origin/main)" ]; exit
fi

if [ "$event" = wait ]; then
  echo $$ > "$dir/waiter"; touch "$dir/told"
  while [ "$(cat "$dir/waiter")" = $$ ] && echo 2>/dev/null; do   # echo fails once Claude is closed
    git fetch -q origin main 2>/dev/null && bash .claude/hive/board.sh
    open=$(ready origin/main); state="$open
finished: $(plan_at origin/main | grep -c '^- \[[xX]\]')"   # what a teammate finished may be what an open task was waiting for
    if [ "$state" != "$(cat "$dir/told")" ] && git diff --quiet "$(git merge-base HEAD origin/main)"; then   # unlanded work: the person is still looking at it
      new=$(echo "$open" | grep -vxF -f "$dir/told"); echo "$state" > "$dir/told"
      if echo "$open" | grep -q '^- [^[]\|^- \[ ' || [ -n "$new" ]; then   # work for Claude, or something new its person has to do
        echo yes > "$dir/woken"; printf 'Open on main for %s:\n%s\nCannot do one of them yet? Say why on its line and land it, then it no longer wakes you: (after D1) when another task has to be done first, [?] as its box when a person has to do something.\n' "$me" "$open" >&2; exit 2
      fi
    fi
    sleep 5
  done
  exit 0
fi

input=$(cat); now=$(date +%s)
case $input in *'"agent_id"'*) exit 0;; esac   # a helper this Claude started: the news is for Claude itself
if [ "$event" = SessionStart ] && echo "$input" | grep -qE '"source": ?"(startup|resume)"' &&   # a second Claude would land the first one's half-finished files
   { kill -0 "$(cat "$dir/waiter")" || [ $((now - $(cat "$dir/checked"))) -lt 60 ]; } 2>/dev/null; then
  echo '{"systemMessage":"Is another Claude still open in this folder? Two of them mix up their work. Type into that one instead, even while it is busy. (If you only restarted, all is well.)"}'; exit 0
fi
: > "$dir/waiter"   # Claude is working again, so nobody has to wake it
if [ "$event" = UserPromptSubmit ]; then   # it also runs when Claude is woken, and when a background job of Claude ends
  woken=$(cat "$dir/woken" 2>/dev/null); echo no > "$dir/woken"
  case $woken$input in yes*|*'"prompt":"<'*) ;; *)   # the person typed: offer the open tasks again afterwards
    asked=$(grep '^- \[?' "$dir/told" 2>/dev/null); echo "$asked" > "$dir/told";; esac
fi
if [ "$event" = PostToolBatch ]; then
  last=$(cat "$dir/checked" 2>/dev/null || echo 0)
  [ $((now - last)) -lt "${HIVE_EVERY:-30}" ] && exit 0
fi
echo "$now" > "$dir/checked"
git fetch -q origin main 2>/dev/null || exit 0
bash .claude/hive/board.sh >/dev/null 2>&1 &   # the page for people, without making Claude wait
new=$(git rev-parse origin/main)
old=$(cat "$dir/seen" 2>/dev/null || git rev-parse HEAD)
echo "$new" > "$dir/seen"
[ "$new" = "$old" ] && exit 0
log=$(git log --no-merges --format='- %an: %s (%h)' "$old..$new" | grep -v "^- $me: " | head -15)
[ -z "$log" ] && exit 0
plan=$(new_in_plan)
text="Teammates landed this on origin/main since you last looked:
$log"
[ -n "$plan" ] && text="$text

PLAN.md changed on origin/main (< is the old line, > is the new one):
$plan

The whole plan as it is now: git show origin/main:PLAN.md"
json() { sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/	/  /g' | tr -d '\r' | awk '{printf "%s\\n",$0}'; }
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}' \
  "$(printf 'New from the team:\n%s' "$log" | json)" "$event" "$(printf '%s' "$text" | json)"
