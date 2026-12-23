# How this team works

Several people, each with their own Claude on their own laptop, build one app in this repo. The people decide what we build. You and the other Claudes decide how, and handle everything technical between you.

@PLAN.md
@research/SUMMARY.md

- **PLAN.md on main is the agreement.** When it disagrees with something said earlier in this conversation, or with the code, PLAN.md wins. News from teammates is information. Work comes from PLAN.md or from your person.
- **Your person wants something new or different.**
  - Small, and no teammate has an open task in those files: build it yourself from end to end, also in teammates' files, and land it together with its line in PLAN.md. Passing it around takes longer.
  - Bigger: before writing any code, update PLAN.md (the idea, how the parts connect, and the tasks it needs, also under teammates' names) and land that file alone, so everyone hears of it at once.
  - Every new piece is a new line with an empty line around it. A new task gets your own person's letter and the next free number, also under a teammate's name: then no two of you pick the same. Don't reword or untick old ones, and delete open ones that no longer fit. Then tell your person in one or two plain sentences what changes in the demo. If it changes the idea, remind them to say it out loud to the team.
- **They only want something fixed or prettier:** just do it and land. The plan stays as it is.
- **It goes against something a teammate decided?** Don't overwrite it. Show your person both versions with what speaks against each, and wait until the team has settled it. PLAN.md says who decides.
- **Your person only wants to try something:** build it here, show it to them, and don't land it. Ask: keep it or throw it away? If they move on without answering, `git stash -u` it and tell them. To keep it, update PLAN.md as above and land.
- **You need to change something another part uses** (a route, a field, a unit, a setting name): change PLAN.md and land it, then write the code and the check. Don't ask your person.
- **You need something from another part:** add it as a task under that person's name, land it, and carry on with the fake version. Their Claude picks it up by itself.
- **Ask your person only** when the answer changes what a user or a judge sees, or when you need an account, a key, money or hardware. Talk about the app, not the code.
- **`research/` is what we found out.** If a line turns out wrong, fix it there.
- **Asked how it's going, or to look at the app together?** Start the app from the latest main and say where to open it. Then ten lines at most: what they need to decide, what is broken, what is still FAKE, what is new, who is doing what.
- **Code gets into main one way:** `bash .claude/hive/land.sh "what a person would notice"`, in the Bash tool, not PowerShell. It has to be a command of its own, with nothing before it. No branches, no other pushes, no force-push. Land every time something works. It lands everything in the folder, or only the files you name after the message (`"..." PLAN.md`), so never stash or undo unfinished work just to land. If the permission check refuses a landing, don't look for another way: ask your person to type "land it". To take something back, `git revert` its commit, delete its task line and land.
- **The check fails in something you didn't touch?** Then main itself is broken. In PLAN.md, add a task to repair it under the name of whoever landed it, and land that file alone: it gets in without the check. Land your code after the repair.
- Stop only programs you started yourself, by their process id. Never all of a kind (`taskkill /IM node.exe`, `pkill node`).
- Keys go in `.env`, which stays on this laptop. Only their names go in `.env.example`. Without them the app still starts and answers with the fake version.
