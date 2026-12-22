# TARS Blueprint Record: craft and forge for visual design: visual questions

The code is the source of truth: check anything here against the code before relying on it.

State: in progress on main.

## Why
TARS's workshop was written for engineers. A designer cannot use it as it is: every decision reaches them as text to
read, and a designer picks by looking; and parts of the process only make sense for code. The task makes
workshop-craft and workshop-forge usable for visual design work, such as a screen, a page or a deck. This pipeline is
its first part. workshop-grill learns to show the options of a question as small rendered samples when they differ in
how they look, and to take the pick in the question dialog under them. It is a general way to ask, so a software
task gets it too, for example for a UI decision. A second pipeline covers visual design tasks themselves: the kind
of work named in the blueprint, the rules a session gets, and what craft and forge do in place of their code-only
parts.

## Planning decisions
- Showing options as samples is a way to ask any decision that can be shown, not a feature for designers only.
  Why: a presentation is mostly text questions, yet picking its font is easier from examples.
  Rules out: a design-only skill for questions.
- A question gets samples whenever its options differ in how they look and the session can draw in its reply.
  Why: a designer does not read walls of text, and the approach holds only if each option is shown rendered.
  Rules out: describing a visual option in words where it could be shown; a setting that turns samples on.
- A question's samples are small and fast. The real design is built in workshop-forge.
  Why: a first try built three full artboards for one question and took minutes; that does not scale.
  Rules out: a full screen or a full artboard per option, built only to ask.
- Samples need not be artifacts.
  Why: a design surface is for the build; a question only needs something to look at.
  Rules out: requiring a design canvas to ask a question.
- The samples are numbered in the reply, and the question dialog under them takes the pick with the same numbers.
  The user can still type an answer or chat.
  Why: it is the shape of a text round, and it still works where samples are only a link or text.
  Rules out: a form in the reply as the pick; a click on a sample as the pick; samples in the dialog's side box.
- A session that cannot draw in its reply, such as a terminal, asks the question as text. When the user asks to see
  the options, the samples go on one private page, which the task reuses.
  Why: no page appears unasked, and a task never has more than one.
  Rules out: a page made for every such question; no way at all to see samples from the terminal.
- The skill text says what to show and where, and names a tool only as an example.
  Why: the skills run in more than one app, and an example helps the agent pick the light way.
  Rules out: text with no tool named; a list of tools per app.
- Samples must show in Cowork and in the Claude desktop app's Code tab. Anywhere else the question may fall back to
  a link or to text.
  Why: both draw HTML inside the reply with the same tool; the terminal has none.
  Rules out: a requirement for the terminal, Chat or Codex.
- Skill text says "visual design" for the designer's kind of work; "design decision" keeps its software meaning.
  Why: the skills already use "design" for software decisions, and an agent reads each of the two one way.
  Rules out: "design work", "design task" and "UI design" in skill text.

## Not in this task
- Chat on claude.ai. Why: it runs no hooks, and what it can show was not checked.
- What Codex can show. Why: not probed; there a visual question falls back as in the terminal.
- A pane, a mod or any other new tool built to show samples. Why: the task uses what a session already has.
- A library of ready-made samples. Why: each sample is drawn for its question.
- Other ways to take the pick: a click on a sample, a form in the reply, the dialog's side box. Why: the dialog under
  the samples was chosen.
