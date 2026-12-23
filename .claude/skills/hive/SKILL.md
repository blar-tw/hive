---
name: hive
description: Start or continue the team's work. Without a plan, makes one with the team; with a plan, does this person's next tasks and keeps going.
disable-model-invocation: true
hooks:
  Stop:
    - hooks:
        - type: command
          command: 'bash "${CLAUDE_PROJECT_DIR}/.claude/hive/news.sh" wait'
          asyncRewake: true
          timeout: 86400
---

Run `git pull -q --no-rebase origin main` first, then read PLAN.md.

# No plan yet, and your person typed only /hive

Ask for three things in one message: their first name (and the email of their GitHub account, if `git config user.email` is empty); their notes from before the event, if they have any (files or pasted text); and their own best idea for the theme, written down before they hear the others. Run `git config user.name "<first name>"` in this repo. Put the notes and the idea in `research/` as described in `research/README.md`, and land them. Then say: the team makes the plan on one laptop, whoever sits there types /hive and the theme, and you start by yourself when there is work for you. End your turn.

# No plan yet, and your person gave the theme

The whole team is at this laptop. Make the plan with them. Someone isn't in `git log` yet? Ask them to type /hive on their own laptop first. Use the names exactly as they are spelled there.

1. **Read.** Go through `research/` one file at a time. Write `research/SUMMARY.md`, at most 100 lines: the facts we can build on, each marked `checked` or `guess`, with its source and whose it is; where two notes disagree; what nobody looked up; and one line per file that says when to open it. Compare claims about the same thing with each other. Don't pick a side yourself.
2. **Question the team.** At most five questions at a time and three rounds, hardest first. Give each question two or three options and say which one you would take and why. Ask only what they alone can answer: which idea, who has this problem, what the judges see in two minutes, what must work, what can go, who is right where the notes disagree, and what looks weak to you. Also who decides when they can't agree, and when it must be finished. Never ask about technology.
3. **Choose the technology yourself:** what you can build fastest, starts with one command, needs the fewest accounts and runs on a free web host such as Render. If the idea stands or falls with something nobody has tried (a sponsor's API, a model, a device) and it can be tried now, try it for five minutes before you write the plan.
4. **Write PLAN.md** with the layout at the end of this file. Don't land it yet: the other laptops start working as soon as it is on main. How to split the work:
   - Things that change together go to the same person. Look for the split where the parts need the least from each other. That is often by feature, not frontend against backend.
   - Every part has its own files. The few files everybody uses (data shapes, entry page, package.json) are finished in the skeleton and belong to one person.
   - If only two parts are really independent, make two. Give the others work outside the code: looking things up, demo data, trying the app, the pitch.
   - A task is something to build or to find out, and ends with something you can see. Several small ones beat one big one. Name the research file it needs, if any.
   - Every task has one name on it, also trying the whole demo at the end.
   - Fake answers mean almost nobody has to wait. Write `(after A2, C1)` at the end of the few tasks that really can't start earlier.
   - What only a person can do (connect main to the web host, get an account, try it on real phones, rehearse) has `[?]` as its box from the start, with their name.
5. **Show them** everything above the line in PLAN.md. Then stop and wait. Change it until they say yes. Build nothing before that.
6. **Build the skeleton** yourself: the app starts with one command, every connection in the plan answers in exactly the agreed shape, and every part has its own file to grow in. One thing already works for real from end to end: a tap on the screen, through the server, to where the data is kept, and back. Everything else may answer with fake data, with the word FAKE next to it in the code. What the app saves while it runs stays out of git, with a leading slash in `.gitignore` (`/data/`, or it also hides `server/data/`). Write `check`: it starts the app on a free port, runs every file in `checks/` (one per part, so nobody shares a file), fails if a connection is broken, and ends with a list of what is still FAKE. Under a minute and without any keys. When the app doesn't start it fails at once instead of waiting. It uses nothing but bash, curl and the app's own language: teammates have Windows and Macs (a Mac has no `timeout`, for example).
7. **Land the plan and the skeleton together.** The other laptops start by themselves. Tell the team what they can open now: the app, and `board.html` in this folder for who is doing what. Then go on with your own person's tasks, as below.

# There is a plan

1. Your person is `git config user.name`. If that name isn't in the plan, ask who they are and set it for this repo.
2. Take the first open task under their name that can be done now. It has to wait for another one? Write `(after D1)` at its end: you are woken when D1 is done. Take one from a teammate only when your person says so: move it under their name and land that first. A task that needs a person before you can go on gets `[?]` as its box, with who and for what. `[?]` lines under your person's name are for them: tell them, and tick it when it's done. After "Finished by", do only what the demo needs.
3. Build it for real, in your part's files, against the connections in the plan. Where another part isn't finished, its fake version is already there. If the task is looking something up, write what you found, with links, in `research/`.
4. Try it the way a user would. No browser tool? `bash .claude/hive/look.sh http://localhost:3000/` takes a picture of a page, as wide as a phone, and says where it is. Look at it. For a big screen, put `1280 720` after the address. Add what proves it to your part's file in `checks/`. Remove its FAKE mark and tick the task in PLAN.md. Then land. Something in it only a person can try? Then its box is `[?]`, with who has to try what.
5. Go straight on to the next task. When you hear that the plan changed, read it before your next edit. If what you are doing no longer fits, undo your edits for it and go back to step 2. Stuck after three tries? Write the cause under the task and make it `[?]`.
6. When no task is left, tell your person in three lines: what works now, what to try, what they need to decide. Then end your turn.

Whenever you stop and the plan still has open tasks you can do, you are woken up with the list, also when a teammate adds or finishes one later. Run `git pull -q --no-rebase origin main` and go on at step 2. Don't ask your person first, unless they told you to wait.

# Layout of PLAN.md

Keep it short. Replace lines instead of adding corrections. Every demo step, every must-work item and every task gets its own line, with an empty line after it: two laptops can then change neighbours at the same moment and git merges them by itself.

    # Name
    ## Idea
    One sentence: what it does, for whom.
    **Demo**

    1. ...

    2. ...

    **Must work**

    - ...

    **If there's time**

    - ...

    **Not doing:** ...

    **Finished by:** day and time. After that only fixes for the demo.

    **Decides when we can't agree:** name

    **People get:** accounts, keys and hardware, each with a name

    ---
    Claude decides everything below. People don't need to read it.

    ## How the parts connect
    How to start it. Every route or function that one part offers another, with exact field names, types and units, and a real example. Setting names. Which file belongs to whom.

    ## Tasks
    [ ] open for Claude, [x] done, [?] waiting for a person: say who and for what.

    ### Ann: name of her part

    - [ ] A1 ...

    - [?] A2 Ann: connect this repo to Render, so the newest main is always online

    ### Bo: name of his part

    - [ ] B1 ...

    - [ ] B2 Go through the whole demo like a judge, with two browser windows as two phones, and fix what breaks (after A1, B1)
