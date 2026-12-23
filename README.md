# How we work

A few people, each with their own laptop and their own Claude, build one app in this repo. The people decide what it does. The Claudes split the work, build it, and tell each other what changed.

**You need:** a GitHub account, git (on Windows: [Git for Windows](https://gitforwindows.org)), and the newest [Claude Code](https://claude.com/claude-code). Nothing else to install.

## Once, by one person

1. On GitHub, press **Use this template** and make a new public repo. Invite the others under Settings → Collaborators.
2. Under Settings → Rules → Rulesets, add a branch ruleset for the default branch with **Block force pushes**. Don't require pull requests.

## Everyone

1. **Everyone:** accept the GitHub invitation, clone the new repo, open Claude Code in the folder and trust it, leave it in auto mode, type `/hive` and answer its questions.
2. **Together, at one laptop:** type `/hive` and the theme. Claude has read everyone's notes, asks questions, and writes one page: the idea, the demo, what must work, what we leave out. Say yes when you all agree.
3. **Everyone's Claude starts by itself,** so leave your laptop and Claude Code open. It does your tasks and puts what works on `main`. Each piece is checked together with the latest `main` before it gets in, so nobody needs branches. New chat, or Claude Code restarted? Type `/hive` again.
4. **You don't write code.** Tell your own Claude what the app should do. It's busy? Type anyway, but never open a second one in this folder. If you change the idea, say it out loud first: your Claude changes the plan and the others hear about it. Only curious? Say "just try it", then tell it to keep it or throw it away.
5. **Look at the real app together** every half hour at first, later every two hours. Everyone names one thing to change. In between, open `board.html` in this folder to see who is doing what. On your phone, `PLAN.md` on GitHub shows the same.

If Claude says a landing was refused, type `land it`.

## For judges

The workflow files (`.claude/`, `CLAUDE.md`) come from our own template, made before the event. Topic research was also done before it. All app code was written during it.
