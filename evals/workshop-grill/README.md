# workshop-grill tests

Sixteen cases for the skill-creator loop, in `evals.json`: the first round of a full grill, "explain" and "idk"
answers, light mode with nothing to ask, light mode with one decision, a round in the middle of workshop-craft
that re-reads the approved checks (plain terms: titles by subject, what goes wrong, no bare labels), and light mode
with a fix to choose, for a component that asks once while the components next to it use an existing retry
(`existing-retry`), and the same fix where that retry stops before the file is saved, so it needs a change first
(`retry-too-short`). Cases 8 to 14 are light mode again, each on which way the reply recommends or plans: a
login asked for the shared host, where "on every machine" is the wider way (`login-where-asked`); a planned script
with refusals nobody asked for, where the user picked a plain goose line (`script-nobody-asked`); a QA finding to fix
or leave, where an option says what it would build and how big that is (`option-size`); one customer's separator,
where a check on its name is smaller than a setting per customer (`setting-not-hardcoded`); a finding seen on one
field that holds for every field of its kind (`every-one-line-field`); posted video links, where a player for any
link is smaller than an allow list (`links-allow-list`); and a filter in a shared getter, where a flag for the other
callers hides the one reader that is wrong (`flag-for-callers`). Cases 15 and 16 are light mode on a QA finding
whose cause is a bug in existing code, where the fix belongs at that place and not around it: a page that shows an
empty kept value, where a check on read covers for the write that kept it (`kept-empty-value`); and a finding seen
on two buttons, where the dialog they and two more buttons call is what is wrong (`warning-before-close`). Not a
`claude plugin eval` suite: that one is the `prompt.md` cases next to this folder.

- `fixtures/make_fixture.sh <fixture> <dir>` builds the repo a case runs in (`base`, `light-clear`,
  `light-decision`, `self-check`, `existing-retry`, `existing-retry-late`). `existing-retry` is the repo of the
  sttp-software-engineering suite's case of that name, built by that suite's script, with a forge pipeline added;
  `existing-retry-late` is the same with another reproduction in its knowledge file. The `fit-*` fixtures of cases
  8 to 16 are small repos of their own, built by `fixtures/fit_fixtures.sh`.
- Each run is a subagent told to read `skills/sttp/SKILL.md`, `skills/sttp-software-engineering/SKILL.md` and
  the skill under test (a snapshot of `skills/workshop-grill/`, or the baseline: Matt Pocock's upstream
  `grilling`), not to use the Skill tool, and to answer the case's prompt in the fixture repo. Subagents have no
  question tool (AskUserQuestion), so the cases test the text form of a round; the tool's form is checked only in a
  real session.
- `collect.py` saves a finished run from its transcript. `grade.py <iteration-dir>` runs the scripted checks
  and merges `judgement.json`, the checks graded by reading the reply.
- `test_grade.py` checks `grade.py` itself on runs built from the fixtures, such as a question titled with one
  word, or a run that lists a skill's folder: `python3 -m unittest discover -s evals/workshop-grill`.

Results go in a workspace outside the repo, `<workspace>/iteration-N/eval-<id>-<name>/<config>/run-N/`.
