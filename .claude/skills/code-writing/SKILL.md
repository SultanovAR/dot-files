---
name: "code-writing"
description: "How to design and write a non-trivial code change so it is right on the first iteration: facts before design, design chosen on sketches, code written for the reviewer, self-review before showing. Use when asked to implement, redesign, refactor or fix something that takes more than a few lines, or to prepare a change for review. Not for one-line edits or pure questions."
---

# Code writing

The aim is a change the user accepts on the first pass. Most rework comes from
a few causes: guarding against cases that cannot happen, building a design
before comparing it with others, not knowing what comes next, leaving the
reviewer's obvious questions unanswered, comments and diffs larger than the
change needs, and tests or claims that were not checked. Each step below
removes one.

## 1. Facts before design

Before proposing anything, find out and report briefly:

- **What inputs can occur.** Check the producers of the data, not only its
  type. Do not design for a case until you have shown it is reachable.
- **How the input varies.** Take samples that differ the way real input
  differs: other periods, other kinds, unusual cases. Read the producer's
  change notes and known issues. A form missing from the sample is not shown
  to be impossible; the code meets it with a clear error, not a guess.
- **What the reference does.** If the change must match another
  implementation, run that implementation and look at its output. Do not
  describe its behaviour from memory.
- **What already exists.** Search the codebase and its dependencies for a
  utility that does the job. If one looks close, try it before ruling it out.

- **Where the base is.** Check that the branch you build on is current, and
  what changed upstream in the files you will touch. Check again before the
  final report.
- **What the project's rules are.** Find the style guide and the formatter
  the project uses, and any review notes the user already received. Apply
  them from the first line, not after being asked.

State each fact with how you checked it. Say plainly which ones you did not
check.

## 2. Choose the design on sketches

Ask the user what is planned after this change if it is not stated; a known
future requirement often decides the design.

Then show two or three designs. For each one give:

- a short sketch of the **calling code**, since that is what people will read;
- what it costs when the known future requirement arrives.

Recommend one and wait for the user's go. Do not write the implementation
before that.

## 3. Write for the reviewer

- Write the simplest code that reads from top to bottom. Handle the special
  case first, then the general one.
- Follow the style of the surrounding code and the user's saved preferences.
  Keep changes to existing code small.
- Assert on a case that cannot happen; do not write a branch for it.
- For each name, ask whether someone new to the code would understand it.
- Keep to the scope. Write anything outside it in the notes for the change,
  not in the code.
- Before showing the diff, read every removed line and ask whether it had to
  go. Put back anything that was reworded, re-wrapped or reformatted without
  need.

### Comments and docs

- A comment describes what the code does now and why. It does not argue
  against the old code or tell the history of the change; that goes in the
  notes for the change.
- Write the shortest comment a newcomer understands. One idea, placed at the
  line it explains. If a comment needs more than three lines, the reason
  probably belongs in the notes.
- A doc comment on a declaration says what the function is for. How it does
  it stays next to the implementation. A small helper gets one or two lines.
- When an existing comment becomes false, change only the words that are
  false. Keep its wording, its line breaks and its shape.
- New comments, tests and docs copy the pattern of their neighbours: same
  sentence form, same level of detail, same terms.
- State only what you checked. If a claim holds on one platform or one
  path, say which.

## 4. Tests

- A new test must fail without the change. Switch the change off, run the
  test, and see it fail. If it cannot fail where you can run it, say so in
  the report.
- A failing test's output names what broke without decoding. Give the values
  under test distinct, readable values, so a wrong one stands out at a glance.
- A test's comment says what the test checks, and nothing the test does not
  check.
- When the expectations of an existing test change, give proof from outside
  the change: the output of the reference, with commands the reviewer can
  run. Put it in the notes for the change.
- Rerun the tests after the last edit, including edits to comments that
  moved code. Say which run covers which state.
- Before trusting a result, check that the binary under test contains the
  change, for example by looking at its output IR. A test runner may not
  rebuild every tool you run by hand.

## 5. Review it yourself before showing it

Read the diff as a strict reviewer would and list the questions they would
ask: "is this always true?", "why this function and not that one?", "what
about arrays?". Answer each one with a test, an assert or a comment. If a
question shows a real gap, fix it first.

- Run the project's formatter and check the diff against its style guide.
- If the user proposes something that cannot work, say so and show the
  evidence. Do not apply it, and do not quietly do something else.

## 6. Report

Lead with what changed and whether it works. Then say what you verified and
how, and what you did not verify. List the open decisions that are the
user's to make.
