---
name: quick
description: Carry one small change from request to "ready for your walkthrough" in a single session — a short spec the user approves, a plan, tests first, the build — when the change is too small to deserve the full spec, plan, build and review sequence. Use when the user asks for a small, well-understood behavior change and wants it done without the whole pipeline ("/quick add a sort by date on the loans list", "small change:", "quick story for", "this doesn't need a full spec"). Checks first that the change really is small and sends it to the spec skill if not. Writes the same documents as the full pipeline, so a change that outgrows it continues there. Not for a feature that needs cutting into stories, not for a change with a design decision in it, and not for a refactor or a typo, which need no spec at all.
---

# Quick

The full pipeline — `spec`, `plan`, `build`, `review` — costs four stages and two gates. For a feature that is the price of getting it right. For a change of a few lines it is the reason people skip the pipeline altogether, and skipped runs are where specs and code drift apart.

This skill is the pipeline folded into one session for a change small enough to fold. It keeps what protects the user and drops what only pays off at size:

| Kept | Dropped |
|---|---|
| the behavior written as scenarios, and **approved before any code** | the decision-tree interview |
| the same spec and plan documents, in the same place | the cut into stories and its proposal |
| tests written first by a separate agent, never edited by the implementer | a clean context between spec, plan and build |
| criteria ticked only by running something | the review stage |
| the user's walkthrough | |

**It adds no rule.** The sibling skills stay the authority for what each document holds and how the build is done: `../spec/SKILL.md`, `../plan/SKILL.md`, `../build/SKILL.md`, beside this skill's folder. Read the sections this skill names when you reach them.

## 0. Does it need a spec at all?

Some requests need none of this. Say so and just do the work:

- **No observable behavior changes** — a rename, a refactor, a dependency bump, a typo in a comment. There is nothing to write a scenario about.
- **The code does not do what a spec under the specs root says** — that is a bug in a built story of a feature not yet merged. The build skill's "Feedback on a step" handles it: strengthen the test, fix the code. Once a feature is merged its specs are gone, and a bug in it is a change like any other.

## 1. Read first

Read `.claude/spec/conventions.md`, the project's agent instructions and the glossary, as the spec skill's Stage 0 says. If the conventions file is missing, bootstrap it per `../spec/references/bootstrap.md` — once per project.

Then read the code the change touches, the tests that cover it, and the `NOTES.md` of the feature it belongs to if it has one. Properly: you will write the spec's Context, the plan and the code from this one reading.

## 2. Is it small? Check, don't feel

The change is eligible only if **every** line holds. Establish each from the code, not from how the request sounds.

- [ ] **One story.** One role, one outcome, said in one sentence; verifiable on its own.
- [ ] **Four scenarios at most**, failure and edge cases included. Count them now, in your head, before writing any.
- [ ] **No design choice**, by the plan skill's four tests: nothing hard to reverse — any schema or data migration counts — no new dependency, no contract changed outside the story, no departure from the project's pattern.
- [ ] **The test levels it needs exist.** None is marked `missing` in the conventions file.
- [ ] **The need is settled.** You can write the scenarios after three questions to the user at most.

Say the verdict in one line. If a line fails, name it and stop: this is a job for `/spec`. Don't stretch the test to be helpful — a change that needed the pipeline and didn't get it is the expensive case.

## 3. Ask what only the user knows

At most three questions, one at a time, in the spec skill's format: open when the user knows something you don't, closed with a recommendation when it is a choice. Never ask what the code says.

Where you would assume, ask — or, if the answer is obvious from what they said, state what you are taking. If a fourth question turns out to be needed, the need is not settled: say so and send it to `/spec`.

Write a resolved term into the glossary at once, as the spec skill says.

## 4. Write the spec

One story document, from `../spec/templates/spec.md`, under the spec skill's **section contract** — the table and the rules below it in its Stage 4. A small change gets short sections, not missing ones.

Where it goes:

- **The change belongs to a feature not yet merged** — its folder, as the next `US-NN`, with a row added to that feature's `README.md` story table, on that feature's branch.
- **It stands alone** — a new feature: its branch and its `feat-NN-<slug>/` folder, as the spec skill's "The feature's branch" and "The documents" say, with a `README.md` from `../spec/templates/feature-readme.md` holding its one story.

Run the spec skill's Stage 5 checks on it. **Status** is `draft`.

## 5. Gate 1, in one message

The document is short, so show it rather than summarise it. The message holds:

1. The story sentence, and the path of the spec.
2. **Every scenario, in full.**
3. Every text the system's user will read, verbatim — if the scenarios don't already show them all.
4. Anything you decided without asking, each with its reason.
5. The walkthrough they will perform at the end.

Then wait. Corrections: edit, re-check, show what changed. Approval: set **Status** to `approved — <YYYY-MM-DD>`. Never on your own judgement, and never write the plan or a line of code before it — this gate is the one thing the short path may not shorten.

## 6. Plan

Write `US-NN-<slug>-plan.md` beside the spec from `../plan/templates/plan.md`, under the plan skill's rules for **The plan**, **The test map** and **What does not go in the plan**. You have already read the code; don't read it again.

**Design choices** must come out as "None", and **Problems found in the spec** too. If either doesn't, the change has outgrown this skill — see below. Otherwise the user is not asked anything here: tell them in one line that the plan is written, and build.

Append to `NOTES.md` what the plan skill says outlives a plan.

## 7. Build

Follow the build skill from "Tests first" to "Verify", whole: the test-writer is a separate subagent briefed with the spec and the test map only, every test is watched failing, the scenario tests are not yours to change, each criterion is ticked by running something, the story's checks run — lint, the lower test levels whole, and this story's end-to-end tests.

## 8. Hand over for the walkthrough

No review stage runs. Prepare the walkthrough, as the build skill's "Prepare the walkthrough" says, then give the user build's report, opening with where to go, the accounts and data loaded and how to stop the system, and with:

- each walkthrough step and what it produced when you performed it, and the steps only they can perform;
- criteria left unticked, each with its reason;
- **what a review would have looked at and nobody did**: any step where you left the plan, any scenario test you sent back to the test-writer, anything you noticed and left alone;
- **how to close the story** — always, last, in plain words: the story is not closed until the user answers here, with feedback on a step or just **"done"**. That answer runs the build skill's close-out — criteria ticked, the commit offered, and on the feature's last story the `NOTES.md` entries proposed for the agent instructions, the file deleted, the decisions that outlive the feature proposed as ADRs, and `/pr` pointed at — it runs the whole suite, end-to-end included. Committing without answering skips all of it.

Offer `/review US-NN` if that last list is not empty — the documents are the ones it expects. Then wait: the user's answer is handled by the build skill's "After the user's walkthrough", in this session, as written.

## When it outgrows the skill

Small changes stop being small while you are inside them: a fifth scenario turns up, the plan needs a migration, a step meets a contract another module depends on. The moment one line of the eligibility check stops holding:

**Stop, and say which line.** Don't finish quietly on the short path. Nothing is lost — the documents are the full pipeline's own:

- before approval: the draft spec goes to `/spec` to be completed or cut into stories;
- after approval, with a design choice or a spec problem in the plan: the user decides it, as the plan skill's "One question at a time" describes, and then the story goes on under `/story US-NN` or `/build US-NN`, with its review.
