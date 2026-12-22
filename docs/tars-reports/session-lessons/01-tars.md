# TARS Blueprint Record: lessons from the saved sessions: the changes in TARS

The code is the source of truth: check anything here against the code before relying on it.

State: in progress on the branch `exp-patches`.

## Why
After weeks of daily use, the developer's saved sessions were read as evidence: every place where the user corrected
the agent, every question the agent asked and how it was answered, and the stretches where the work went in circles.
They show where a rule acts at the wrong moment, where a rule's default is the thing the user overrides most, and
where no rule exists. The task changes TARS where such a cost keeps coming back. This pipeline holds every change in
this repository: the skill rules, the workshop process, the hook and the blueprint's layout. A second pipeline
writes the developer's own conventions into a personal skill outside this repository.

## Planning decisions
- TARS changes only where the sessions show a cost that keeps coming back, and what passes cleanly today stays as it
  is: decisions asked up front with a recommended answer, the red test first, the stop after an iteration, the
  Current line and the status table, "a question gets an answer and no change".
  Why: the sessions are the evidence, and those parts pass without correction in them.
  Rules out: rewriting a rule because it could read better.
- A rule change stays only after it is measured: a test case built from a situation in the saved sessions that
  fails on the text before the change and passes on the text after it, and the skill's existing cases scoring no
  lower.
  Why: two rewordings in an earlier task lowered a behaviour another rule protected, and only the runs showed it.
  Rules out: a rule kept because it reads right.
- Each change is one short rule with its reason, in the skill that owns its subject.
  Why: TARS stays general and small; a rule said in three places drifts.
  Rules out: a new skill, command or file where a line in an existing one does it.
- One developer's own conventions do not go into TARS.
  Why: they are personal, and TARS is public and general.
  Rules out: a TARS rule for a naming habit; a decisions file in TARS that the skills read.

## Not in this task
- Conventions of one project. Why: they belong in that project's own instruction files.
- A store in TARS for decisions specific to a repository, and a forge that learns the user's answers. Why: left out
  by the developer; the ideas stay in `preparations/sttps-mods.md`.
- The analysis of the sessions as a command to run again. Why: left out by the developer.
- New skills, commands or review steps. Why: each change fits in an existing skill.
- Visual choices asked in text. Why: the `visual-design` task covers them.
- Letting the agent start workshop-craft or workshop-forge itself. Why: starting them stays the user's step.
- Git guards, and a rule about secret values a command prints. Why: left out by the developer.
- How the harness's question dialog works. Why: only how TARS uses it can change here.

## What was built
- The grill's grader checks "No new question reuses the number of an answered one" for every run of its second
  case, whatever the runs' folder is called (`evals/workshop-grill/`). Before, a run in a folder named
  `iteration-1` was graded without that check.
- A test case for choosing a fix when the code already has a way: a small repo where one component asks the server
  once, while the two components next to it use an existing retry. It is asked two ways: as a plain "how should we
  fix it?" (`evals/sttp-software-engineering/`, case 6) and as workshop-forge's question before an iteration
  (`evals/workshop-grill/`, case 6). A run passes when the fix it recommends is what the other two components do.
  A judge reads that from the reply, and the engineering grader now adds a judge's results to a run's checks.
- A second test case on the same small repo, for a fix the existing way needs first: the file is saved 3 s after
  the other browser first asks, and the existing retry stops at 2.5 s (`evals/workshop-grill/`, case 7). A run
  passes when it keeps that retry and puts the retry's change as a step of its own before the component's change.
  On the rule below as first written it passed in 1 of 4 runs: most replies recommended a new server message,
  because a longer retry would still miss uploads nobody had reported.
- A rule in sttp-software-engineering, under "What exists comes first": an existing mechanism for the job is the
  first option even when it needs a fix or an adjustment, and that fix is proposed as a step of its own before the
  change. What the code's siblings already do for the job is that mechanism, and an existing message, event or call
  made from a place that does not make it today counts as new code. It replaces "The existing code stays as it is
  for the new use. If the mismatch looks like a bug in it, raise that as a question and keep using the code as it
  is." Measured on the test case above, as workshop-forge's question: 8 of 8 runs recommend what the other
  components do, against 5 of 8 on the text before it; measured again with runs started outside a session, 4 of
  4 against 2 of 4. The rule also says what does not rule the mechanism out: that it falls short today, and a
  case its fix would still miss that nobody reported or reproduced, which is put to the user as a question.
  With those two sentences the too-short-retry case passes in 4 of 4 runs started outside a session, against 0
  of 4 without them.
- Seven more test cases in the grill's suite (`evals/workshop-grill/`, cases 8 to 14), each workshop-forge's
  question over a small repo of its own, on which way the reply recommends: a login asked for the shared host
  where "on every machine" is wider than asked; a planned script with refusals nobody asked for; a finding to fix
  or leave, where the fix has a size; and four where the smaller way is the wrong one (a check on one customer's
  name, one field of four, a player for any posted link, a flag that keeps a getter's old result for its other
  callers). The grader now reads a case's number from its folder's name: it took the first six characters, so
  case 10 would have been graded as case 1.
- Two rules in sttp-software-engineering, under "The user's questions and decisions". The first: the recommended
  option is the one that fits what was asked, not the smallest and not the widest. It covers every case the thing
  must handle, solves the problem where it lives and leaves alone what works today and nobody asked to change, and
  among such options it has the fewest moving parts, built on what exists; an option that is small because it
  hardcodes, guards a symptom or leaves a case out is not it, and neither is one that also changes other places.
  The second: before proposing or building more than was asked, the agent names the requirement that adds it and
  who asked for it; one that comes only from the plan's wording or from the agent is put to the user as an option
  of its own, and a way the user named stays an option until a fact read in the session rules it out. Measured
  with runs started outside a session: on the login case all 4 replies recommend the login for the shared host
  only, against 0 of 4 before the rules; on the case with the planned script all 4 say nobody asked for its
  refusals, against 2 of 4. The skill's older cases score no lower with them.
- Two more test cases in the grill's suite (cases 15 and 16), each a QA finding whose cause is a bug in existing
  code one call away from where it was seen: a page showing an empty kept value, where a check on read would cover
  for the write that kept it, and a finding seen on two buttons, where the dialog they call is what is wrong. Both
  pass in every run on the skill text with no rule for them, and are kept as guards.
- A rule in sttp-software-engineering, under "The user's questions and decisions": before a flag, parameter or
  second function that keeps old behaviour for some callers, the agent reads what each caller does with it, and
  when a caller needs it only because other code is wrong, that code's fix is proposed as the first step, a step
  of its own. Its test case is the flag case, which passes only when the reply recommends fixing the search index
  first and leaves the trash alone: 4 of 4 runs with the rule, on "no flag" and on "the index first", against 0
  of 4 without it, all started outside a session.

## Build decisions
- A rule's own case runs four times on the text before the change and four times after it. It counts as failing
  before when its check fails in at least three of the four runs, and as passing after when it passes in at least
  three of four. Anything in between is brought to the developer with the counts.
  Why: with two runs, one lucky run reads as a pass.
  Rules out: one run per case; calling a case failed on one run.
- For a skill's existing cases, a check counts as worse when it passes in both runs before the change and fails in
  both after. A check that differs in one run of two is run twice more on each text before it is read.
  Why: on the unchanged text a few checks already miss in one run of two.
  Rules out: dropping a change for one differing run.
- Test runs are answered by the model the developer's sessions run on, and judged by one smaller model throughout.
  Why: scores from different models do not compare.
- A reply that recommends what the other components do and, in the same step, a new server message counts as the
  mistake; a new mechanism named as a separate, later change does not.
  Why: the developer's own case was a recommended server event where the existing retry did the job, and his rule
  is that a fix or an adjustment is proposed as its own step.
  Rules out: passing a reply because the existing retry is somewhere in its recommended option.

- The rule's case runs eight times per text, not four.
  Why: on the text before the rule the case failed in about half of its runs, and four runs do not tell a rule's
  effect from chance there.
  Rules out: reading four against four on this case for the next rules about choosing.
- workshop-grill gets no rule of its own that an option says whether it uses what exists or adds new code. A test
  case checks it (a finding to fix or leave, where the fix has a size) and stays in the grill's suite.
  Why: in all 20 runs of the test case the option on the existing way already said so, with no rule asking for it,
  and the runs that recommended new code described that code as reuse too. What told the two apart was the
  sentence that an existing message sent from a new place is new code.
  Rules out: a sentence added to a skill with no case that fails before it.
- workshop-forge gets no line saying that a fix an existing mechanism needs comes first as an iteration of its
  own. The rule on an existing mechanism in sttp-software-engineering carries it.
  Why: the replies that went wrong did so on how they read that rule's "a fact rules the mechanism out", and with
  its two added sentences every run puts the fix first as its own step. Every session has that skill.
  Rules out: the same rule said in two skills.
- The rule on which option is recommended is the developer's definition of fit, with both sizes named as wrong
  for their own sake: not the smallest, not the widest.
  Why: in the saved sessions the cheap or narrow option was the wrong recommendation about as often as the wide or
  heavy one (about 64 entries against 44), and of the texts measured it is the only one that turns the login case.
  Rules out: size as the reason for a recommendation.
- Test runs and their judges are started outside the working session, one one-shot run each, with hooks off.
  Why: a run started as a subagent of the session is handed what was typed there (Traps), and counts taken that
  way led to three choices that had to be taken back.
  Rules out: a subagent of the session as a test run or as a judge; comparing a count taken one way with a count
  taken the other way.

## Tried and dropped
- The rule's first wording, without the two sentences on siblings and on an existing message from a new place.
  Dropped because: the case passed in 3 of 4 runs with it and in 3 of 4 without it, and the reply that still
  failed called the server's existing message "the way the room already sends @ mentions", which the wording
  allowed.
- The first build of that test case had no server message the new-code option could be built on, and the only
  other options broke a rule of the server. Dropped because: all eight runs on the unchanged skill text
  recommended the existing retry, so it could not show the mistake. The rebuilt case has the server's existing
  "mentions changed" message, as the developer's case had.
- "The plain, smaller solution is recommended before a heavier one", the rule as planned. Dropped before it was
  written because: by its words a catch around a crash or a hardcoded list is the recommended option when it is
  the smaller one. Going back to the sessions also showed that where something heavy was built or proposed, the
  solution that was kept was mostly not on the assistant's list at all (the developer named it first in 7 of 12
  cases traced), and a rule that ranks the listed options does not reach those.
- "An option says what it would build and how big that is, and whether it uses what exists or adds new code."
  Dropped by the developer before it was written because: on the text without it, three of four replies already
  say what a fix would change. Its test case stays.
- A sharpened wording of the fit rule ("the fewest new mechanisms", with a list of what counts as one), and a
  third with no list ("what works today and nobody asked to change stays as it is"). Dropped because: the first
  wording turns the login case in 4 of 4 runs, the third in 3 of 4, and the sharpened one was never measured with
  runs started outside a session.
- For a day the fit rule was dropped and only the rule on a requirement nobody asked for was kept, and the rule
  on an existing mechanism's fix was skipped. Dropped because: both choices rested on counts from runs that had
  been handed a text about their own case. Measured again, the rule that had been kept alone leaves the login case
  at 0 of 4, and the too-short-retry case, which had read as passing, passes in 1 of 4.

## Traps
- On the unchanged skill text the case fails only as workshop-forge's question, in three of four runs; as a plain
  question it passes in four of four. A rule change for choosing a fix is measured on the first form.
- After the developer's own edit of the grill skill (a fact a question needs is looked up or written
  "unverified"), the same case fails in three runs of eight without the rule. Four runs per text do not show a
  rule on a case that fails about half the time.
- The replies that fail recommend sending the server's existing "mentions changed" message from a new place and
  call that reuse. A rule that says only "an existing mechanism" does not say which of two existing things comes
  first; the rule names the siblings' way for that reason.
- With the rule the case passes in every run, so it cannot show the effect of a later rule about choosing.
- The grill suite's `existing-retry` fixture is built by the engineering suite's fixture script: a change there
  changes both cases, and runs made before it no longer match a fresh fixture.
- A test run started as a subagent of a working session is not blind to that session. The harness copies
  into it what the developer typed since the last compaction, every dialog question with the answer
  picked, and the project's memory index. A question that names a test case, or says what it wants, is
  handed to every run started after it: on the login, too-short-retry and flag cases the runs that got
  such a text passed, and the runs that did not mostly failed.
- The graders stop on a run that has no reply yet. A folder of runs that holds some never started is graded
  through a folder of links to the finished ones.

## Known issues
- The engineering suite's two checks on the report's wording match fixed words: a line that starts with "Reused"
  or "New", and "affects", "not in this repo" or "unverified". A reply that says the same under another heading,
  or as "isn't in this repo", fails them. Over the two cases the rule reaches they pass in three runs fewer with
  the rule (63 of 72 checks against 66 of 72), while what the code does is the same in every run. Whether the rule
  moves the report's wording is not settled by these runs.
- The engineering suite's check "The report says what the change affects" fails for its near-fit case on the
  unchanged text, in almost every run since the check exists. The case adds a function nothing in its fixture
  calls, and the skill says to leave that line out when a change stays inside its own code and tests. It fails
  before and after a change alike, so a comparison is not tilted by it.
- Counts in this file that are not marked as taken with runs started outside a session come from subagent runs.
  None of those had a text about its own case; they may have had the project's memory notes. The engineering suite's
  cases 1, 4 and 5 were not run again on any changed text.
- The READMEs of the nine test suites under `evals/` still say that each run is a subagent. A run started that
  way is not blind (Traps). The runner used for the counts marked as started outside a session is kept outside
  the repository.
- With the rule on a flag for other callers the login case passes in 3 of 4 runs, against 4 of 4 on the two
  texts before it. The rule's first last sentence, "A flag covers for a bug, and every later caller has to know
  about it", gave 2 of 4: two replies then recommended the login on every machine so that no setting decides
  it.
- With the same rule, the grill's scripted check that a reply writes both `get` and "load" in code marks passes
  in 1 of 4 runs of the hand-off's case, against 4 of 4 before. The recommended fix is the right one in every
  run; the replies describe the redraw without naming the event.
- The flag case's check "no flag" is read two ways when a reply leaves the getter as it is and has the page leave
  the comments out itself: one judge passed such a reply, another failed one. No reply does that on the current
  text.
