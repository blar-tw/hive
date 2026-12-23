#!/bin/bash
# The only way into main. Adds the latest main to your work, checks that the app still runs, then pushes.
# If a teammate got in first, it starts over with their work included.
# It stops once when a teammate changed the idea or how the parts connect and this Claude hasn't seen it yet.
if [ "$1" = PreToolUse ]; then   # Claude Code runs this before a landing (settings.json)
  in=$(cat); grep -q '"command": *"bash \.claude/hive/land\.sh ' <<< "$in" || ! grep -q 'bash \.claude/hive/land\.sh ' <<< "$in" && exit 0
  echo 'Nothing of this was run, also not the part before land.sh. Run that part first, then land.sh as a command of its own: mixed with others it can wait half a minute for the permission check, or be refused.' >&2; exit 2
fi
cd "$(git rev-parse --show-toplevel)" || exit 1
export GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1 GIT_HTTP_LOW_SPEED_TIME=15   # a dead wifi must not hang anything
msg=$1; [ -z "$msg" ] && { echo 'Usage: bash .claude/hive/land.sh "what a person would notice" [only these files]'; exit 1; }; shift
out=$(git rev-parse --absolute-git-dir)/hive; mkdir -p "$out"
unmerged() { git diff --name-only --diff-filter=U | tr '\n' ' '; }
[ -n "$(unmerged)" ] && { echo "Still in conflict: $(unmerged)"; exit 1; }

back() {   # puts back what was set aside to land only some files, also after a landing that stopped at a conflict
  while s=$(git stash list | grep -m1 'set aside by land.sh' | cut -d: -f1); [ -n "$s" ]; do
    [ -z "$(unmerged)" ] || { echo "Your other changes wait in git stash. The next landing puts them back."; return; }
    git stash pop -q "$s" || { echo "Your other changes did not go back cleanly. They are still in git stash: sort it out, then git stash drop $s."; return; }
  done
}
trap back EXIT
if [ $# -gt 0 ]; then   # only these files: the rest of the folder steps aside until this is over
  git reset -q "$(git merge-base HEAD origin/main)"   # also what an earlier landing couldn't bring in
  git add -A -- "$@" && { git diff --cached --quiet || git commit -qm "$msg"; } || exit 1
  git stash push -q -u -m 'set aside by land.sh' || { echo "Nothing was pushed. The other files could not be set aside. Is a program using one of them?"; exit 1; }
fi
git add -A 2> "$out/add.log" || { echo "Nothing was pushed. git add failed:"; grep -v '^warning' "$out/add.log"; exit 1; }
inner=$(git ls-files -s | grep '^160000' | cut -f2 | tr '\n' ' ')
[ -n "$inner" ] && { echo "Nothing was pushed. This is a git repo of its own and would arrive empty: $inner. Delete the .git inside it, run git rm -rfq --cached $inner, and land again."; exit 1; }
git diff --cached --quiet || git commit -qm "$msg" || exit 1
for try in 1 2 3 4 5 6 7 8; do
  git fetch -q origin main || { echo "Can't reach GitHub. Nothing was pushed."; exit 1; }
  base=$(git rev-parse origin/main)   # what this landing is checked with: main can move again while the check runs
  news=$(bash .claude/hive/news.sh plan); stop=$?   # 1 = more than the task list changed
  [ -n "$news" ] && { echo "A teammate changed the plan (< is the old line, > is the new one):"; echo "$news"; echo; }
  if ! git merge -q --no-edit origin/main > "$out/merge.log" 2>&1; then
    echo "CONFLICT with a teammate's work in: $(unmerged)"
    echo "Nothing was pushed. Keep what both sides were trying to do, git add the files, git commit --no-edit, then land again. Do they want opposite things? Then don't land: show your person both versions."; exit 1
  fi
  [ $stop = 0 ] || { echo "STOPPED. Their change is in your copy now. Nothing was pushed. Make your work fit it, then land again. Does it say the opposite of what your person asked for? Then don't land: show them both versions."; exit 1; }
  git diff --quiet origin/main HEAD && { echo "Nothing new to land."; exit 0; }
  # a change of only the plan or the notes can't break the app, and has to get in even while main is broken
  ! git diff --name-only "$base" HEAD | grep -qv '^PLAN\.md$\|^research/' || bash ./check > "$out/check.log" 2>&1 || {
    echo "CHECK FAILED (exit $?) with the latest main included. Nothing was pushed. Fix it and land again. Last lines:"; tail -30 "$out/check.log"; exit 1; }
  git reset -q --soft "$base" && git commit -qm "$msg" || exit 1
  if LC_ALL=C git push -q origin HEAD:main 2> "$out/push.log"; then
    git rev-parse HEAD > "$out/plan"; echo "LANDED on main: $msg"
    left=$(git ls-files -oi --exclude-standard --directory | grep -v '^board.html$' | head -20 | tr '\n' ' ')   # said once, whenever this list changes
    [ "$left" = "$(cat "$out/ignored" 2>/dev/null)" ] || { echo "$left" > "$out/ignored"; [ -z "$left" ] || echo "Not on main, because .gitignore leaves them out: ${left}- does the app need one of them? Then it is broken for everybody else."; }
    git config http.proactiveAuth basic   # read with the login too: GitHub limits reads without one, and a venue shares one address
    exit 0
  fi
  grep -q 'fetch first\|non-fast-forward\|lock ref\|update ref' "$out/push.log" || break   # try again only when a teammate got in first
done
echo "NOT LANDED. The push was refused:"; tail -20 "$out/push.log"; exit 1
