---
name: pr
description: Check a finished spec-driven feature as a whole before it goes to the main branch — every story closed, the branch up to date with main, lint and the whole test suite end-to-end included, the branch's diff free of what must not be merged — then draft the pull request, remove the feature's spec folder from the branch and open the pull request once the user confirms. Use when a feature's last story is closed and the user wants its pull request ("/pr", "open the PR for feat-03", "is this feature ready to merge", "run the full suite before the PR"). Fifth stage of spec-driven development, once per feature, from a clean context; writes a pr-check.md document and fixes nothing — a failing check goes back to build, on the story that broke it. Not for a single story, and not for a branch whose work has no spec.
---

# PR

Fifth stage of a five-stage pipeline, run once per feature rather than once per story. Build and review run each story's own checks: lint, every test level below end-to-end whole, and at end-to-end only that story's test files. The whole end-to-end suite is too slow to run several times per story, so it runs here, once, on the code the merge will produce. This is where a story that broke another story's scenario — in this feature or in another — is caught.

A fresh context on purpose, as for review: you see the specs, the branch and the code, never the conversations that built them. Your job is to find, not to fix. **You change no code, no test, no spec, no plan** — the one exception comes last: once the user approves the pull request, you remove the feature's spec folder from the branch. What you find goes into the feature's `pr-check.md`, and build answers it, story by story.

## Which feature

The user names one. If they don't, take the feature whose spec folder the branch's diff against the main branch touches; if it touches several or none, ask.

If the branch already holds the commit that removed the feature's folder (see "The pull request"), the feature went back to work after its pull request opened — a reviewer asked for a change. Propose to `git revert` that commit to bring the specs back, and do it only with approval; nothing below runs without the specs. This run removes them again at the end.

The feature lives in `feat-NN-<feature-slug>/` under the specs root that `.claude/spec/conventions.md` names. You write `pr-check.md` there, beside its `README.md`.

## Is the feature finished?

The PR check is not where a story gets finished. Stop and say what is missing if any of these fails:

- **Every story is closed** — each spec in the feature's story table has **Status** `approved` and every acceptance criterion ticked. A criterion still unticked is a story whose close-out has not run: name it, and point at build ("done US-NN").
- **The feature's `NOTES.md` is gone** — if it is still there, the last story's close-out did not run.
- **The working tree is clean**, `pr-check.md` aside — uncommitted work is not what the pull request will carry. List it and ask the user to commit it or set it aside. Never commit it yourself.
- **The branch is the feature's own**, `feat-NN-<feature-slug>` like its folder — not the main branch, not another feature's.

## Read before judging

1. **The project's agent instructions** (`CLAUDE.md` or `.claude/CLAUDE.md`, `AGENTS.md`) — lint and test commands, how the app runs, the doc language, and the commands that must not be run without asking. Respect that last list.
2. **`.claude/spec/conventions.md`** — the test levels and the end-to-end setup.
3. **The feature `README.md`**, and every story's spec: Scope, decisions and non-goals, scenarios.
4. **The branch against the main branch** — the commit list, and `git diff <main>...HEAD`.
5. **The previous `pr-check.md`**, if one exists — see "A second round".

Plans and review documents are not needed: they judged each story, and you judge the feature.

## Up to date with main

Fetch, and check whether the main branch has moved since the branch left it. The suite must run on what the merge will produce, not on a branch that will be different once merged.

If it has moved, propose bringing it in — a merge, or a rebase if the agent instructions or the branch's history show that habit — and do it only with the user's approval: it is their branch. A conflict is not yours to resolve: stop and list the files.

## Check

Establish each point by running or reading something specific, and record the evidence.

### 1. Lint and the whole suite

Run lint and every test level, **the whole end-to-end suite included**, as the agent instructions say — once. Start the app if end-to-end needs it; if the instructions say to ask first, ask. Record each level's result, and the output of every failure.

Rerun each failing test once, alone. If it passes on its own, it is still a finding — flaky, or dependent on the order the tests run in — but say so: don't report it as a regression.

### 2. Every failure gets an owner

For each failing test, establish two things from the test and the history, not from a guess:

- **The scenario it proves** — the `feat-NN: <scenario title>` in its name: the code names the feature, even one already merged whose specs are gone. A test without a feature code proves behavior that no spec in the pipeline covers.
- **The story that broke it** — the branch's commits that touched what the test exercises: `git log` on the files involved and, if that doesn't settle it, `git bisect` over the branch's commits, running that one test. Name the story from the commit and the specs' Scope. If you cannot tell, say so and give what you found.

The finding goes to build **on the story that broke it**, not on the story that owns the scenario — that one was finished and verified before. Two cases are the user's instead:

- **The two specs contradict each other** — the breaking story's spec says the old behavior goes, and the other scenario still promises it, with nothing in either spec acknowledging the change. That is a spec problem.
- **The breaking story is not on this branch** — the test fails on the main branch too. That is a note: it predates the feature.

### 3. The branch's diff

What only shows on the feature as a whole — don't re-judge what each story's review already judged:

- **Changes outside every story's Scope** — scope creep, or someone else's work on the branch.
- **Leftovers** — debug output, a skipped or focused test, commented-out code, a TODO with no story to answer it, stray files.
- **What must not reach the main branch** — secrets, local configuration, generated files the project does not commit.
- **Every scenario still has its test** — search for each `feat-NN: <scenario title>` of the feature: a later story may have removed or renamed one.

## Classify every finding

| Kind | Meaning | Goes to |
|---|---|---|
| **Blocking** | a failing check, a scenario without its test, something that must not reach the main branch | build, on the story named |
| **Should fix** | a leftover, a change outside every Scope | build, or the user waves it through |
| **Note** | a flaky test, a failure that predates the feature, a problem outside it | the user |
| **Spec problem** | two specs that contradict each other | the user, as a possible amendment — never fixed here |

Each finding gets a number, the test or file, what is wrong, the evidence, and the story it goes to. Don't propose the fix beyond a sentence: the route is build's.

## Write the check

Use `templates/pr-check.md`, in English whatever the doc language, as `feat-NN-<feature-slug>/pr-check.md`. It is a working document between this skill and build, never committed: its final round ends up in the pull request's body (see "The pull request"). It records the branch and the main-branch commit it was checked against, the suite output, and the findings by kind.

### A second round

When `pr-check.md` already exists, build has answered it. Check its findings first: each one is **resolved** (show the evidence), **still open**, or **disputed by build** — read the reason and judge it; a dispute you still hold goes to the user. Then run every check above again, whole: a fix for one story can break another's scenario. Rewrite the document: previous findings with their status, then the new ones.

## The pull request

Only when nothing is blocking, and the user has had the should-fix findings and either sent them to build or waved them through.

Draft the title and the body from the feature `README.md` and the specs, in the doc language — or in the project's pull-request template, if the repo has one, filled in. The title carries `feat-NN`: once the folder is gone, the history is where the spec skill finds the numbers already taken.

- what the system can do once this is merged, that it could not before;
- the stories, each with its one-line user story and a link to its spec **at the last commit that holds it** — a permalink with the commit hash on the host (`<repo URL>/blob/<hash>/<path>` on GitHub), since the folder is removed before the pull request opens;
- the decisions that span the feature, from its `README.md`;
- the checks: lint and every test level with their result, end-to-end whole included;
- the notes and waved-through findings a human reviewer should know about;
- the PR check itself, last: the whole `pr-check.md` of the final round, in English as written, inside a collapsed `<details><summary>PR check (round N)</summary>` block. Drop its "← Feature" link and the note addressed to build: the folder they point at is gone.

Show the draft, then ask, in one question: remove the feature's folder in a last commit; push the branch; open the pull request against the main branch. **Never push or open it without that answer**: it is visible to others. Never merge it: the user merges it on the host, and that merge is what lets the next feature start — the spec skill refuses a new one while a feature branch waits.

**Removing the specs.** Once a feature is merged its specs are history: what outlives it is already in the tests, the glossary, the ADRs and the agent instructions, and a spec left in the tree is a description of behavior that later work will contradict while agents still find it. So the main branch never receives them. Delete the whole `feat-NN-<feature-slug>/` folder in its own commit whose message names `feat-NN` and the feature, and delete the uncommitted `pr-check.md` from disk with it: its content now lives in the pull request's body. The specs stay in the branch's history and in the pull request, where the body's permalinks point. If the user declines, leave the folder and say that it will reach the main branch.

Open the pull request with the host's command-line tool, `gh` on GitHub: write the body to a file in the scratchpad, then `gh pr create --base <main> --head <branch> --title "<title>" --body-file <file>`, and give the link it prints. Check `gh auth status` before the user's answer, not after: if it is not logged in, the login is the user's (`gh auth login`, interactive) — ask for it with the question, never work around it with a token of your own. First `gh pr list --head <branch> --state open`: if one is already open — a second round after a change request — pushing updates it; don't open another, and update its body with `gh pr edit <number> --body-file <file>` so the PR check it carries is the latest round. If there is no tool, or no remote, give the title and body ready to paste.

## Report

- The feature, the branch, and the main-branch commit it was checked against; whether it was brought up to date.
- Lint and tests per level, failures with their output.
- The findings, blocking first, one line each, with the story each goes to.
- The path of `pr-check.md`, which stays uncommitted.

End with exactly one of:

- **Ready for the pull request** — the draft and the question above; once answered, the commit that removed the specs, the pull request's link, and that the merge into the main branch is theirs to do on the host before the next feature starts.
- **Back to build** — the blocking findings, grouped by story. For each story, the user runs `/build US-NN` on the PR check ("fix the PR check of feat-NN") — the build skill's "After the PR check" — then `/pr` again in a clean context.
