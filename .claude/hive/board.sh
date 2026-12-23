#!/bin/bash
# Draws board.html from PLAN.md and the commits on main: who does what, what waits for a person, what just landed.
# news.sh runs it after every look at main. Open board.html in a browser: it reloads itself. Git ignores it.
cd "$(git rev-parse --show-toplevel)" || exit 0
dir=$(git rev-parse --absolute-git-dir); main=$(git rev-parse -q --verify origin/main) || exit 0
[ -f board.html ] && [ "$main" = "$(cat "$dir/hive/drawn" 2>/dev/null)" ] && { touch board.html; exit 0; }
grep -qx board.html "$dir/info/exclude" 2>/dev/null || { mkdir -p "$dir/info"; echo board.html >> "$dir/info/exclude"; }
html() { tr -d '\r' | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }
{ cat <<'HTML'
<!doctype html><html lang="en"><meta charset="utf-8"><meta http-equiv="refresh" content="5"><meta name="viewport" content="width=device-width">
<title>board</title><style>
*{box-sizing:border-box;margin:0}body{font:15px/1.4 "Segoe UI",system-ui,sans-serif;color:#111;background:#fff6dc radial-gradient(#e4dcc6 1.4px,transparent 1.6px) 0 0/13px 13px;padding:26px}
h1,h2,b.n{font-family:Impact,"Arial Narrow Bold",sans-serif;font-weight:400;letter-spacing:.03em;text-transform:uppercase}
header{background:#111;color:#fff;padding:18px 26px 20px;margin:-26px -26px 26px}h1{font-size:44px;line-height:1.1;color:#ffd23f;text-shadow:3px 3px 0 #ff3ea5;transform:skewX(-6deg);transform-origin:0 100%}
header p{max-width:75ch;margin:6px 0 14px}.bar{height:22px;border:3px solid #fff;max-width:640px}.bar i{display:block;height:100%;background:#ffd23f}
.box{background:#fffdf4;border:4px solid #111;box-shadow:7px 7px 0 var(--c,#111);padding:16px 18px;margin-bottom:28px}h2{font-size:25px;line-height:1.1}
.you{background:#ffd23f}.you p{margin-top:9px}b.n{background:#111;color:#fff;padding:1px 9px 2px;margin-right:7px;display:inline-block}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(265px,1fr));gap:0 28px;align-items:start}h2 span{float:right}
.part{color:#6b6455;margin-bottom:10px}.now{background:var(--c);color:#fff;padding:9px 12px;margin:0 -18px 12px;font-weight:600}.now small{display:block;font-weight:400;opacity:.95}
ul{list-style:none;padding:0}li{padding:5px 0 5px 25px;position:relative;border-top:1px solid #e4dcc6}li:before{content:"\2610";position:absolute;left:2px}
li.x{color:#6b6455}li.x:before{content:"\2714";color:#2a9d8f}li.q:before{content:"?";font:22px/1 Impact;color:#e0218a}li small{color:#6b6455;display:block}
.t{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.new p{padding:6px 0;border-top:1px solid #e4dcc6}.new time{float:right;color:#6b6455;padding-left:12px}#old{display:none;background:#e63946;color:#fff;padding:8px 14px;margin-bottom:20px}
</style>
HTML
  git show origin/main:PLAN.md 2>/dev/null | html | awk -F '\t' '
    NR == FNR { if (!(tolower($1) in last)) last[tolower($1)] = $2; next }   # who landed when, newest first
    function short(s) { gsub(/[`*]/, "", s); return s }
    /^# / && title == "" { title = substr($0, 3) }
    /^#/ { part = $0 }
    part ~ /^## Idea/ && idea == "" && /^[^#*]/ { idea = $0 }
    /^### / { n++; i = index($0, ":"); who[n] = i ? substr($0, 5, i - 5) : substr($0, 5); what[n] = i ? substr($0, i + 1) : "" }
    /^- (\[.\] )?[*]*[A-Z]+[0-9]+/ && n {
      k++; own[k] = n; box = match($0, /^- \[.\] /) ? substr($0, 4, 1) : " "; t = short(box == " " && !RLENGTH ? substr($0, 3) : substr($0, RSTART == 1 ? RLENGTH + 1 : 3))
      match(t, /[A-Z]+[0-9]+/); id[k] = substr(t, RSTART, RLENGTH); text[k] = t; state[k] = box ~ /[xX]/ ? "x" : box == "?" ? "q" : "o"
      all++; of[n]++; if (state[k] == "x") { ticked++; ok[n]++ } else todo[id[k]] = 1 }
    END {
      printf "<header><h1>%s</h1><p>%s</p><div class=bar><i style=\"width:%d%%\"></i></div><p>%d of %d tasks done</p></header><div id=old></div>\n", title, short(idea), all ? 100 * ticked / all : 0, ticked, all
      for (j = 1; j <= k; j++) if (state[j] == "q") {   # what a person has to do: the words after the last "Name: "
        w = who[own[j]]; s = text[j]; for (p = 1; p <= n; p++) while ((i = index(s, who[p] ": "))) { w = who[p]; s = substr(s, i + length(w) + 2) }
        you = you "<p><b class=n>" w "</b>" s "</p>" }
      if (you != "") printf "<section class=\"box you\"><h2>Needs a person</h2>%s</section>\n", you
      split("#1f6feb #c2187a #1d7a6f #7b2cbf #b5541c #b3202c", color, " "); print "<main>"
      for (p = 1; p <= n; p++) {
        now = open = ask = done = ""
        for (j = 1; j <= k; j++) if (own[j] == p) {
          wait = ""; if (state[j] == "o" && match(text[j], /\(after [^)]*\)/)) { m = split(substr(text[j], RSTART + 7, RLENGTH - 8), need, /[ ,]+/); for (i = 1; i <= m; i++) if (need[i] in todo) wait = wait " " need[i] }
          s = text[j]; sub(/ *\(after [^)]*\)/, "", s)
          if (state[j] == "o" && wait == "" && now == "") now = s
          else {
            s = "<li class=" state[j] "><div class=t>" s "</div>" (wait ? "<small>waits for" wait "</small>" : "") "</li>"
            if (state[j] == "x") done = done s; else if (state[j] == "q") ask = ask s; else open = open s } }
        printf "<section class=box style=\"--c:%s\"><h2>%s<span>%d/%d</span></h2><p class=part>%s%s</p><div class=now><small>%s</small>%s</div><ul>%s</ul></section>\n", color[(p - 1) % 6 + 1], who[p], ok[p], of[p], what[p], tolower(who[p]) in last ? "<br>last landed <time data-t=" last[tolower(who[p])] "></time>" : "", now ? "Now" : "Nothing left for Claude right now", now, open ask done }
      print "</main>" }' <(git log --no-merges --format='%an%x09%at' origin/main | html) -
  echo '<section class="box new"><h2>Just landed</h2>'
  git log --no-merges -12 --format='%an%x09%at%x09%s' origin/main | html | awk -F '\t' '{ printf "<p><time data-t=%s></time><b class=n>%s</b>%s</p>\n", $2, $1, $3 }'
  cat <<'HTML'
</section><script>
const ago=s=>s<90?'just now':s<5400?Math.round(s/60)+' min ago':Math.round(s/3600)+' h ago',now=Date.now()/1e3
document.querySelectorAll('time').forEach(e=>e.textContent=ago(now-e.dataset.t))
const age=now-new Date(document.lastModified)/1e3;if(age>600){old.style.display='block';old.textContent='Last look at main: '+ago(age)+'. Is Claude Code open on this laptop?'}
</script></html>
HTML
} > "$dir/hive/board.tmp" && mv "$dir/hive/board.tmp" board.html && echo "$main" > "$dir/hive/drawn"
