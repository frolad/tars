# Changelog

Changes from 0.7.0 on. Each version's section is also its GitHub release's text.

## 0.8.1

How the agent chooses what to recommend: four rules in `skills/sttp-software-engineering/SKILL.md`, which TARS loads
at the start of every session. Each was kept only after a test case built from a real session failed without it and
passed with it.

### Changes

- A way the code already has for the job is the first option, even when it needs a fix. The agent proposes that fix
  as a step of its own, before the change, and does not add new code beside it. What the code next to the change
  already does for the job counts as that way, and an existing message, event or call sent from a place that does
  not send it today counts as new code. That the existing way falls short today does not rule it out, and neither
  does a case its fix would still miss that nobody reported: the agent asks you about that case. Before, the rule
  was "The existing code stays as it is for the new use", and an agent added a second way next to a retry that was
  slightly too short.
- The agent recommends the option that fits what was asked, not the smallest and not the widest. It covers every
  case the thing must handle, solves the problem where it lives and leaves alone what works today and nobody asked
  to change. An option that is small because it hardcodes today's values, guards a symptom or leaves a case out is
  not it, and neither is one that also changes other places. Before, a login asked for one shared host was
  recommended for every machine.
- Before proposing or building more than was asked, the agent names the requirement that adds it and who asked for
  it. A refusal, a guard, "safe on every machine" or "the same everywhere" that comes only from a plan's wording or
  from the agent is put to you as an option of its own and is not built in silently. A way you named stays an
  option until a fact read in the session rules it out.
- Before a flag, a parameter or a second function that keeps old behaviour for some callers, the agent reads what
  each caller does with it. When a caller needs it only because other code is wrong, the agent proposes that code's
  fix as the first step, and the callers then need nothing. Before, a flag was added to a shared getter and a bug
  in another reader was left for later.
- `/workshop-grill`: a subagent that looks up a fact starts with a fresh context, not a copy of the conversation,
  and a grill is done only when every fact a question needs is looked up or written "unverified".

### For contributors

- Start a skill's test runs outside your working session, each as its own `claude -p`. A run started as a subagent
  of a session gets what you typed there, every question dialog with the answer picked, and the project's memory
  notes copied in, so a question that names a test case reaches every run started after it. Counts taken that way
  led to three choices in this release that had to be taken back
  (`docs/tars-reports/session-lessons/01-tars.md`, Traps). The suites' READMEs still describe a run as a subagent.
- `evals/workshop-grill/` has eleven more cases, 6 to 16: each is workshop-forge's question before an iteration,
  over a small repo, and is graded on which way the reply recommends. Their repos are built by
  `fixtures/fit_fixtures.sh` and by the engineering suite's fixture script. The grader reads a case's number from
  its folder's name; it took the first six characters, so case 10 would have been graded as case 1.
- `evals/sttp-software-engineering/` has one more case, 6, the same fix to choose asked as a plain question, and
  its grader adds a judge's results to a run's checks.
- `docs/tars-reports/session-lessons/` is the record of the task these rules come from. It is in progress: the rules
  on questions, on "done" and on forge's steps follow in later versions.

## 0.8.0

tars-mod is now part of tars: there is no separate tars-mod plugin any more.

### Changes

- In Claude Code, TARS comes with its mod: `/sttp-mode`, `/sttp-guards` and `/workshop-questions` answer at once, and
  the status line and the Pipeline pane work as before. Their two `/config` switches, Status line and Pipeline pane,
  are now under `tars`, and the status line starts with `⚠ tars:` instead of `⚠ tars-mod:`. Codex runs TARS as
  before, without the mod.
- Had `tars-mod@tars` installed? `/plugin marketplace update tars` moves it over to `tars`, with your `/config`
  switches. From a clone, delete the old link: `rm ~/.claude/skills/tars-mod`.
- TARS can be added in claude.ai, under Customize → Plugins, for Cowork and Chat. claude.ai refused it before,
  because the plugin's folder held the mod's own manifest. In Cowork the hooks run: the rules load at session start
  and before the first edit, `/tars:tars-doctor` and `/tars:sttp-guards` answer, and the git guard asks before a
  commit. Cowork runs no mods, so it has no status line or pane. Chat runs no hooks, so there STTP applies only when
  Claude picks its skill or you type `/tars:sttp`; Chat was not checked.
- TARS has an icon, `.claude-plugin/icon.png`.

### For contributors

- The mod is `hooks/tars-mod.js`, with its tests in `hooks/tars-mod.test.ts`; `claude plugin test .` runs them.
  Its `modules` entry is in `hooks/mod.json`, which only `.claude-plugin/plugin.json` names. Codex reads
  `hooks/hooks.json` and skips every hook in a file with a `modules` key, so it never sees the mod.

## 0.7.5

tars-mod goes to 0.7.5 with the plugin, with no change of its own.

### Changes

- `/workshop-forge` no longer loses the end of a pipeline after a compaction. Claude Code re-attaches only the first
  5,000 tokens of a skill after a compaction, and workshop-forge had grown to about 6,000, so the steps from the Done
  when check to the pipeline done were cut, the hardening phase among them. Those steps now live in
  `skills/workshop-forge/end-of-pipeline.md`, which the agent reads once every iteration is done, and again after a
  compaction. The rules for starting a pipeline from a session, with no blueprint, moved the same way, to
  `from-session.md`. The rules themselves did not change.

### For contributors

- workshop-forge's `SKILL.md` is now about 4,660 tokens. A rule needed only at one step goes into a file next to it,
  with a line in `SKILL.md` that says when to read it, so `SKILL.md` stays under the 5,000 tokens that survive a
  compaction.
- The ten workshop-forge cases that reach the moved text ran with the old text and the new: 203 of 204 checks with
  the old, 201 of 204 with the new, and every run with the new text read the file its step needs.

## 0.7.4

tars-mod goes to 0.7.4 with the plugin, with no change of its own.

### Changes

- `/workshop-forge` ends a pipeline with a hardening phase. After the Done when check and the glossary merge, it
  offers three picks: every kind of check your session has a skill for, in the order cleanup (such as Claude Code's
  simplify), code review, QA, recommended; QA only; or no hardening. An answer in your own words, such as the code
  review alone, is taken as said. Before, the end of a pipeline suggested a commit and asked which review skill to
  run.
- The offer is built from the kinds of skills the session lists, not from their names, so a cleanup or review skill
  released later, or one of your own, is offered by its kind. A skill of another kind that checks or improves the
  change, such as a security review, joins the first pick. When the session lists no QA skill and the agent sees no
  way to start the software, it may leave QA out of the first pick and says why.
- A cleanup's changes are an iteration of their own, reviewed before the code review starts, so that the code review
  reads the cleaned code.
- QA is checking the running software the way its users reach it, such as pages in a browser, API calls or an MCP
  server's tools; tests and reading the code are not QA. It starts once the fixes you took from the code review are
  built. The agent lists the QA skills the session has, numbered, with no recommendation, and its own QA as one more
  pick. A skill that tells how to start the app and sign in counts as a QA skill, whatever its description calls it.
  The agent's own QA checks every place that shows the pipeline's change, in the ways its users reach it, and reports
  what it checked and what it did not. After QA's fixes are built, the checks they touch run again.
- The findings of the code review and of QA go through the mini grill. Each is checked in the code first, and a QA
  finding in the running software too. A wrong one is shown with what the code says. Each one that holds is a
  decision with a recommendation, and each fix you take is an iteration. Findings about code the pipeline did not
  change are shown apart, with one question for the group: fix the ones you name, postpone them, or leave them; the
  code review's and QA's each get their own. Before, such a finding was listed and not fixed.
- After an iteration with a significant change, such as a page as its users see it, the report may suggest a small
  QA of it, on its own line right before the question to continue. It runs only if you ask: the iteration then goes
  on with the QA and the fixes for what it finds, and the next iteration waits. A plain "continue" runs the planned
  iteration.
- The task record's format names the hardening phase in State, and QA findings not fixed in Known issues.

### For contributors

- The workshop-forge evals have seven new cases on the hardening phase and the QA suggestion: `review-pick`,
  `qa-skills`, `own-qa-offered`, `own-qa-run`, `findings-grill`, `qa-suggested` and `cleanup-by-kind`. Cases
  `end-of-pipeline` and `task-done` go through the new offer, and `reorganization`, a pure move, checks that its
  report suggests no QA.
- Three fixtures run the eval repo as an app, `region-served`, `region-fixed` and `region-link-next`: `serve.py`
  serves the monthly page, its JSON and the admin sales list on a free local port after a sign-in, and logs each
  request to `serve.log`. The grader reads that log and the run's commands to tell whether a run reached the app,
  since a run can delete the log.
- The record of this version's task: `docs/tars-reports/hardening/`.

## 0.7.3

TARS and its optional mod, tars-mod, are both at 0.7.3. Update the mod together with the plugin.

### Changes

- An iteration that `/workshop-forge` adds to a running pipeline gets a name that reads in order where it runs. A
  fix that runs after 6.7 and before 6.8 is 6.7.a, and the next one 6.7.b. Before, it took the next free number of
  its category, such as 6.20 in a category planned up to 6.19, so a status table read 6.7, 6.20, 6.8.
- Work that an iteration not yet done needs first splits that iteration. Its row keeps its name, with the status
  SPLIT, and its parts are the rows right under it: 6.8.a, the new work, then 6.8.b, what 6.8 was planned to do. A
  part splits the same way, into 6.8.b.a and 6.8.b.b.
- No name already in a plan changes, so every earlier mention of an iteration, in a report or a note, still points
  at it. At the end of its category an added iteration takes the next whole number, as before.
- A split iteration is done when all its parts are. A release point, or another pipeline's wait, that names it
  stays as written, and `/workshop-forge` tells you which pipeline can start once the last part is done. Before, the
  work map's format said to rewrite the wait when such an iteration was split.
- The note that tells `/workshop-forge` which iteration is next, and the mod's status line and pipeline pane, read
  the new names. An older mod skips them: with an iteration such as 6.7.a next and every other one done, its status
  line says the pipeline is done.
- What does not change: the iterations already in a blueprint keep their numbers, a planned iteration that only
  moves keeps its number, and a new plan from `/workshop-craft` is numbered with whole numbers.
- The testing rules say where test cases come from: what is already known about the real data, such as earlier runs
  and their counts, bug reports, logs, the task records in `docs/tars-reports/`, your examples, and under
  `/workshop-forge` the blueprint's recons and knowledge files. Each path the change touches that this data reaches
  gets its own test, and values that take the same path are one case. An invented case tests what the agent
  expects; a case from a real run tests what the data holds.
- Code that the change calls without changing it, that this data reaches and no test covers, gets its test in the
  same change. That code already works, so the test cannot fail first: the agent proves it by breaking the code
  once and putting it back.

### For contributors

- The workshop-forge evals have four new cases on the name and the place of an added iteration: `fix-named-after`,
  `needed-first`, `second-find` and `split-release`, with two fixtures whose plans hold lettered names,
  `writer-moved` and `access-split`.
- The workshop-forge and workshop-craft graders read lettered names, and the workshop-craft grader has tests of its
  own, `evals/workshop-craft/test_grade.py`.
- The testing evals have a fourth case, `cases-from-recon`: a change to how a document's citations are fixed, where
  a dry run's notes show the paths the real data takes. Its grader breaks each path in a copy of the repo to see a
  test fail.
- When you judge eval runs with a second agent, give it copies of the reply and the repo with the run's path taken
  out. A reply names files as links with the full path, and a run's folder says which version of a skill it used.
  The record of this version's task, `docs/tars-reports/iteration-numbers/`, has the details under Traps.

## 0.7.2

### Changes

- `/workshop-forge` deletes old code as soon as nothing planned needs it: the iteration that deletes it runs right
  after the last iteration that needs that code, on its own, and not in a cleanup at the end of the pipeline. A plan
  that has it later is reordered. Before, old code stayed until the end, and the iterations before it wrote code only
  to keep it working, such as a write to both the old store and the new one, which was deleted later anyway.
- When an iteration is planned to write such code, the agent proposes the earlier cleanup instead, before writing it.
- A cleanup can come while something still uses the old code. The agent first looks through the whole repository for
  what does, tells you what stops working and until which iteration, and goes on only after you confirm. The tree
  still builds and the tests still pass in between: what they need is stubbed with the least code that does it.
- When you keep such code, the iteration's report says what it keeps working, the tests that check it, and the
  iteration that deletes it, so you review the diff knowing which lines are deleted later.
- `/workshop-craft` proposes a task's split the same way: the iteration that deletes the old code comes right after
  the last one that needs it, and where that order leaves a part of the system not working for a while, the proposal
  says what stops working and until which iteration, for you to confirm.

### For contributors

- The workshop-craft evals have an eleventh case, `split-old-store`: the split of a task that moves sales from a
  file store, which pages, an intake and three jobs use, to SQLite.
- The workshop-forge evals have four new cases on the same repo, partway through that move: `delete-next`, where
  the next iteration must be the delete of the old store though the plan has it at the end; `skip-offer`, where the
  planned write to both stores must be put to the user before any code; `kept-write`, where the user keeps that
  write and the report must name the iteration that deletes it; and `missed-caller`, where a job the plan never
  mentions still reads the old store.
- The workshop-forge grader can post a sale to that repo's intake, and tells a question asked before the code from
  the wait for "continue" after a done iteration.

## 0.7.1

### Changes

- The coding rules ask for no wasted work while the code is written: nothing computed or fetched twice, no query or
  file read inside a loop when one before it does, independent requests and queries run at the same time, nothing
  slow added to startup or a hot path. New code next to a function that does it the slow way does not copy it; that
  function stays as it is, and the report names it.
- The coding rules also ask for no state that can be derived from other state, one function with a parameter instead
  of copy-paste with a small change, early returns instead of deep nesting, and no long-lived closure that keeps
  large values alive.
- These checks hold for the code a change writes. They never on their own make the agent change code that already
  exists: the report names the cost instead. They take their ideas from Claude Code's bundled `/simplify` skill.

### For contributors

- The coding evals have a seventh case, `parallel-fetches`: an async dashboard added next to a function that awaits
  its two requests one after the other. The coding grader also finds `async def` tests.

## 0.7.0

The first public version of TARS and of its optional mod, tars-mod, after 0.5.4 and 0.1.10.

### Platforms

- Native Windows: Claude Code and Codex CLI, checked in real sessions on Windows 11.
- The Claude desktop app, checked on Windows 11, with the mod's status line and pipeline pane.
- macOS, through the hook and mod tests that CI runs.

### Changes

- Session notes in `~/.tars` (the `paused-`, `guards-off-` and `forge-` files) are deleted at session start once
  untouched for 30 days, in Claude Code and Codex. Before, they were never deleted. The settings files stay.
- `/tars-doctor` says when a session goes on from a conversation TARS could not trace, such as a move to the
  background that Claude Code did not record: the session's pause, git guard switch and pipeline did not come along.
- The mod no longer redraws its status line when a subagent's turn starts.
- On Windows, the hooks and the mod keep their notes in the same folder: `HOME` when it is set, else your profile
  folder. Before, with no `HOME`, as in a normal Windows terminal, the mod wrote its notes to a folder named
  `undefined\.tars` inside the project, and the hooks never saw them.
- The README tells Windows users how to get a real `python3`: a fresh Windows has only the Microsoft Store's
  shortcut, on which every hook fails.

### For contributors

- CI runs on every push and pull request: the hook tests on Linux, macOS and Windows with the newest Python, and on
  Linux with Python 3.9 too, and the mod tests on all three with Claude Code's latest release.
- `tests/windows/` sets up a Windows 11 VM in Docker for the checks CI cannot run: real sessions in Claude Code,
  Codex and the desktop app. Its README has the steps and what each check should show.
- The skill tests' graders for sttp-enforce, workshop-glossary-bootstrap, workshop-grill, workshop-glossary and
  workshop-forge no longer fail a run for reasons outside the skill. Each fixed grader has a `test_grade.py` next to
  it that checks the grader with no model.
