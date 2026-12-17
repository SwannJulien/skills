---
name: build
description: Implement one user story from its approved specification (a US-NN-*-spec.md document) and its plan, then tick off its acceptance criteria and run its end-to-end verification. Use when the user wants a specced and planned story built ("build US-03", "implement this story", "/build"). Third stage of spec-driven development — has a separate agent write failing tests from the spec's scenarios, writes the code that makes them pass without touching them, runs lint, the lower test levels whole and the story's own end-to-end tests, reports which criteria it could not verify, then answers the review's findings ("fix the review of US-03") and the pull-request check's ("fix the PR check of feat-03"), handles the user's walkthrough feedback and closes the story out when they confirm it ("done", "done US-03", "walkthrough OK", "step 2 of US-03 isn't right"). Not for compiling or running the project, and not for feature work that has no spec.
model: sonnet
---

# Build

Third stage of a five-stage pipeline. The specification is approved, the plan is written. A separate agent turns the scenarios into failing tests; you make them pass, verify the rest, and report honestly on what you could not verify. Stage 4 (`review`) then checks your work from a clean context, and you answer its findings before the user's walkthrough.

Two agents on purpose. Tests written by the agent that writes the code test what it built, not what was asked. The test-writer sees the spec and the plan's test map, never the steps, so its tests encode the spec.

## Which story

The user names one. If they don't, read the feature `README.md` and take the first story whose acceptance criteria are not all ticked — then confirm before writing anything.

Each story lives in its own folder under the feature: `feat-NN-<feature-slug>/US-NN-<slug>/`, holding `US-NN-<slug>-spec.md` and `US-NN-<slug>-plan.md`. If the plan is missing, stage 2 has not run — say so and stop. If a `US-NN-<slug>-review.md` sits beside them with open findings, this run answers it — go to "After the review". If the user brings the feature's `pr-check.md` ("fix the PR check of feat-03"), take the story they name, or else the first one it sends an open finding to, and confirm — go to "After the PR check".

One story per run. The stories were cut to be shippable alone; implementing two at once forfeits that.

## Read before writing

1. **The project's agent instructions** (`CLAUDE.md` or `.claude/CLAUDE.md`, `AGENTS.md`) — build and verify commands, code language, house style, and the commands that must not be run without asking. Respect that last list: it exists because something in this project bites. Where they describe style, naming or structure, the code outranks them; where they require something, they bind — see "Build it".
2. **`.claude/spec/conventions.md`** — where specs live, the test levels, and how a walkthrough is performed.
3. **The feature's `NOTES.md`**, beside its `README.md`, if it exists — facts and traps earlier stages found in this code, each with a pointer. The plan was written with it, but an entry the plan didn't need can still bite your route.
4. **The spec**, whole. The acceptance criteria are your definition of done. The scenarios are the behavior you owe. **Decisions and non-goals** is binding — a non-goal is not a nice extra to add.
5. **The plan**.

## Tests first

### 1. Dispatch the test-writer

One `general-purpose` subagent, briefed per `references/test-writer.md`: the spec's path, the plan's **Test map** section pasted in, the test levels and commands. Never the plan's path, never the steps.

If your agent cannot dispatch subagents, write the tests yourself before reading the plan's steps, from the spec and the test map alone, under the same rules — and say in your report that the separation was not available.

### 2. Watch them fail

Run every test it wrote or rewrote. Each must fail **because the behavior is missing**: an assertion on the new behavior, a not-found on the endpoint the story adds, a compile error on the symbol a step introduces.

| Result | Meaning | Action |
|---|---|---|
| fails, behavior missing | the test works | go on |
| passes before any code is written | it tests nothing, or the behavior already exists | read it and find out which; a test that tests nothing goes back to the test-writer, existing behavior goes in your report |
| fails for another reason — a broken fixture, a selector into a page that already exists, a misconfigured harness | a test bug | send it back to the test-writer with the output |

Send tests back, don't fix them: continue the same subagent if your agent can, otherwise dispatch a fresh one with the same brief plus the failure. A test you patched is a test the implementer wrote.

End-to-end tests need the app running. Start it as the agent instructions say; if they say to ask first, ask. If it cannot be started, carry on with the other levels and report the end-to-end tests as written but not run — their criteria stay unticked.

## Build it

You are the implementer. **The scenario tests are not yours to change.** They are the spec in executable form, and editing a test until it passes is the same act as rewriting the spec to match what you built. If you believe a test is wrong, decide which kind of wrong before going further:

- **It asserts something the spec does not say**, or contradicts it — a test bug. Send it back to the test-writer, quoting the scenario.
- **It matches the spec, and the spec is what's wrong** — see "When the spec is wrong".

Unit tests for internals the plan creates are yours to add where they help; they don't carry a scenario's name.

Work down the plan's steps in order. Follow the surrounding code's conventions — naming, comment density, error handling, idiom — over your own preferences; a change that reads as foreign is a change the next reader distrusts.

**The code is the source of truth for how things are done here** — style, naming, structure, patterns — over the plan, the agent instructions, ADRs, the glossary and the maps where they merely *describe* it. Descriptions go stale: where one disagrees with the code, follow the code and report the disagreement so the human corrects the document; never edit the document to match. Three limits:

- **A document's explicit requirements still bind** — a *must* or *never*, a stated constraint, a declared migration, what must not be run. Code that falls short of one is debt to report, not an example to copy.
- **A defect is never a pattern.** Don't reproduce a security or correctness problem because the code next to yours has it; write the correct version and report the existing one.
- **The spec decides the behavior you add** — the code doesn't have it yet.

Where the code disagrees with itself, follow the pattern nearest to what you change — unless a declared migration names the other one — and say which.

The plan is a route, not a contract. If a step turns out to be wrong or impossible, do the right thing instead and **say so in your report**, with the reason. What you may not do is quietly implement something that doesn't satisfy the acceptance criteria.

Stay inside the story. Problems you notice outside it get reported, not fixed — an unrelated improvement smuggled into the diff is how a reviewable story becomes an unreviewable one.

**Behavior is written once: in the code and its tests.** Don't also describe what the story does in a document — the agent instructions, the glossary, a README, a rules page: the day the behavior changes, that copy is wrong and nothing fails. The agent instructions take commands and traps, the glossary takes words, and a reason takes a comment where the code is, or an ADR.

A comment gives its reason in its own words. It never cites a spec, a story or a section of a document: the specs are history once the feature is closed, and a section moves. An ADR may be named — it outlives the feature.

### When the spec is wrong

If implementation shows the spec is wrong — contradictory, impossible, or resting on a false premise — **stop and report it**. The human amends the spec; the plan may need redoing.

Do not rewrite the spec to match what you built. A spec edited to fit the implementation is no longer a specification, it is a description, and the whole pipeline stops being worth running.

Finish everything that does not depend on the problem, and state plainly what you left out.

### What the next story should know

When building shows you a durable fact about the code — one a later story would otherwise rediscover, a trap the plan missed — append it to the feature's `NOTES.md`, creating the file if needed, headed `# <Feature name> — notes`:

```markdown
- **<The fact, stated plainly>**
  `<path and identifier that show it>`.
  Found: build US-NN, <YYYY-MM-DD>. Affects: <what a later story would trip on>.
```

One fact per entry, with its pointer. Read the file first and don't repeat an entry. Never edit or delete one, even one the code now contradicts — report it; pruning is the human's.

## Verify

Two things, in order.

**1. The acceptance criteria.** Go through them one at a time and establish that each actually holds — by running something, not by reading your own diff and feeling confident. Then tick the box in the spec file: `- [ ]` → `- [x]`. The test criterion holds when every scenario has a test carrying its name — search for them — and every one passed red before the code and green after.

That checkbox edit is the **only** change you may make to the spec document on your own initiative. The one other edit is an amendment the user has approved — see "Amending the spec" below.

Leave unticked anything you could not verify, and say why in your report. An unticked box is useful information; a ticked box that isn't true poisons every later stage.

**2. The end-to-end verification walkthrough.** Perform it, in order, as written, through the interface it names — for a UI, drive it with the project's end-to-end browser harness, not with a database shell or a request tool. Where it needs something you cannot do — a browser you must not install, a service you must not start, a click only a human can make — do every step you can, then stop and tell the user exactly which step they need to perform and what they should see.

Record what each step you performed actually produced — the response, the screen, the row — next to what the step says you should see. Your run is not the user's walkthrough and never stands in for it: they judge whether what was observed is what they meant, and they can only judge what you show them.

Run **the story's checks**, with the commands in the agent instructions:

- lint;
- every test level below end-to-end, **whole** — not only this story's tests. They are cheap, and they catch most of what a story breaks elsewhere;
- at end-to-end, **only the test files the plan's test map names** — its rows and its **Existing tests this story changes**.

The whole end-to-end suite is slow and grows with every feature, so it does not run per story: it runs once per feature, at the pull-request check (`/pr`), on the code that will be merged. A story that broke another story's scenario is caught there and comes back here — see "After the PR check".

If a level the test map needs has no harness, the spec should have opened with an enabler for it; say so, and say which scenarios the verification therefore rests on the walkthrough alone.

**The fingerprint.** Each time the story's checks pass, run `scripts/fingerprint.sh <specs-root>` — beside this file — and put the hash in your report as `Verified at: <hash>`. It is one hash of the code as it stands: `HEAD`, every uncommitted change and every untracked file, the specs folder left out. It lets the close-out tell whether anything changed since everything was last verified, instead of verifying it all again on principle. Never record one over a failing check.

## Report

- What you built, and any step where you departed from the plan and why.
- The scenario tests per level, how each failed before the code, any sent back to the test-writer and why.
- Criteria ticked, criteria left unticked and why.
- How far you got through the end-to-end walkthrough: each step you performed with what it produced, and the exact steps left for the user.
- Lint and test output — including failures, with the output. Never report a story as done over a failing check. If everything passed, `Verified at: <hash>`.
- Anything you noticed and deliberately left alone.
- The entries you appended to `NOTES.md`, and any existing entry the code contradicts.
- Anything you believe is wrong in the spec.

State completion plainly when it is true and verified. When it isn't, say which part isn't, without hedging the rest.

End by pointing at the next step: **run `/review US-NN` in a clean context**, then the walkthrough. Don't offer to close the story out yet.

## After the review

Review writes `US-NN-<slug>-review.md` beside the spec and fixes nothing; its findings are yours to answer. Read it whole, then take every **blocking** and **should fix** finding in order:

- **A weak test** — a scenario's test that does not assert what the scenario says. Send the scenario, the finding and the test to the test-writer to strengthen it; watch it fail; then fix the code if it fails for the behavior.
- **A surviving mutant** — review's mutation testing found a line of yours that the code can change without any test noticing. If review filed it as a weak test, send it to the test-writer as above, with the mutation the tool made. A strengthened test may pass at once, since the code may already be right: then run the mutation tool on that file again and see the mutant killed. If review filed it as behavior no scenario asks for, remove that behavior rather than cover it. Either way, never write a test yourself to kill a mutant: a test written to make a line pass proves the code, not the spec.
- **Anything else in the code** — fix it as in "Build it", and re-verify every criterion the fix could touch. A criterion review unticked is ticked again only once you have established it holds.
- **A finding you believe is wrong** — don't fix it. Mark it disputed, with your reason and the evidence. You don't get to win the argument: the next review round judges it, and a dispute it still holds goes to the user.

Notes and spec problems are the user's, not yours — leave them.

Fill each finding's **Status** in the review document — `fixed`, or `disputed — <reason>` — and edit nothing else in it. Run the story's checks again, then report: each finding with what you did, their output with its new `Verified at: <hash>` if it passed, and the next step — `/review US-NN` again while any blocking finding was fixed or disputed, otherwise the user's walkthrough, with the system prepared for it as below.

## Prepare the walkthrough

The user's only work at the walkthrough is the walkthrough itself. Whoever hands the story over for it — review when its verdict is "ready for your walkthrough", this skill once the review's findings are answered or a walkthrough fix is in, the story and quick skills — first leaves the system ready to drive:

1. **Running, on the code as it stands.** Start it as the agent instructions say, so that it outlives your turn — detached, or as a background process — never in the foreground of a command that dies when you finish. If it is already running — the end-to-end tests started it — reuse it, but restart it if it started before the last code change and does not reload by itself. If the instructions say to ask before starting it, ask once, in the handover, and start it on the answer.
2. **From the walkthrough's starting state.** The end-to-end tests leave data behind. Put the state back to its known starting point and load the walkthrough's setup — the accounts and data the conventions file's **End-to-end walkthrough** section names — with the project's own commands.
3. **Checked.** Reach the walkthrough's interface the way its first step does — load the page, call the endpoint, run the binary — and see it answer. A system that does not answer is not ready: say what failed, with its output, instead of handing over as if it were.

The handover then opens with what the user needs to begin: where to go (the URL, or the command), the accounts and data loaded, and the command that stops what you started. Where something cannot be made ready — a service you must not start, a credential only the user has — say exactly what is missing and the command that would do it. Leave the system running until the user is done with it: at the close-out, say it is still up and how to stop it, and stop it only if they ask.

## After the user's walkthrough

The report is not the end of the story. Once review says the story is ready, the user performs the walkthrough themselves — it is their acceptance test — and comes back with one of two things: feedback on a step, or a confirmation that it all works.

### Feedback on a step

Before changing anything, say which kind it is — the two need different fixes:

- **A bug** — the code does not do what the spec says, and a scenario's test passed anyway, so that test is too weak. Send the scenario, the user's observation and the test back to the test-writer to strengthen it; watch it fail; then fix the code. Re-verify every criterion the fix could have touched, and untick any that no longer hold. Then prepare the walkthrough again, so the user retries the step on the fixed code.
- **A change of expectation** — the code does what the spec says, and the user now wants something else. Fixing only the code leaves the spec describing behavior that no longer exists, and the next story is planned against it. Treat it as an amendment.

If you can't tell which it is, quote the scenario or criterion and ask.

### Amending the spec

Propose the amendment before applying it, in one message:

1. The exact edit to the spec — the scenario, criterion or walkthrough step as it will read.
2. A dated line to add under **Decisions and non-goals**: what changed and why, in the user's words.
3. The other stories it affects. Read the feature `README.md` and the specs of the stories not yet built; name each one whose Context, scenarios or decisions this change makes wrong, and the feature README's own decisions if they are affected.

Apply it only once the user approves — spec edit, then the test-writer updates that scenario's test and you watch it fail, then the code change, and the README if it is affected. Do **not** edit other stories' specs: list them in your report so the user amends them before planning them.

Never amend the spec to absorb a bug. If the code is wrong, the code changes.

### Walkthrough confirmed

When the user says the walkthrough passed — "done", "done US-NN", or any plain confirmation — close the story out — without being asked:

1. **Has the code changed since it was last verified?** Run `scripts/fingerprint.sh <specs-root>` and compare the hash with the last one recorded over passing checks: the `Verified at:` of your latest report in this conversation, or, if you have none, the **Fingerprint** of the review document when its verdict is "ready for walkthrough".
   - **Same hash** — nothing has changed since every criterion was checked and the story's checks passed. Don't check or run any of it again: tick the criteria that were waiting on the user's steps, now that you have their observed result, and go to step 3.
   - **Different hash, or none to compare with** — the walkthrough's feedback changed the code, or you cannot tell. Re-verify **every** acceptance criterion, including those ticked before the walkthrough; untick any that no longer hold; tick those that were waiting on the user's steps. Then step 2.
2. Run the story's checks again and record the new fingerprint.
3. Report: criteria ticked, any left unticked and why, lint and test output — or, when the hash matched, that nothing was rerun and the hash that shows why — amendments made and the stories they affect, and whether the walkthrough's system is still running, with the command that stops it.
4. If everything holds, say the story is done and offer to commit it. Never commit without being asked. If walkthrough feedback changed more than a line or two of code, offer `/review US-NN` first: those changes are unreviewed.
5. If this was the feature's last open story, go through its `NOTES.md`. The file belongs to the feature, so no other feature will read it: an entry that holds beyond this feature — a fact an agent fixing a bug with no spec would need — belongs in the project's agent instructions. Propose those entries, rewritten in that file's style, and apply them only with approval: it is the user's file. Once the user has answered, delete `NOTES.md`: what outlives the feature is now in the agent instructions, and the rest would only go stale — no one updates it once the feature is closed. Report this step every time it runs, even when it has nothing to propose — "no entry to promote, `NOTES.md` deleted" — and say plainly when there was no `NOTES.md` at all.
6. On the same last story, go through the feature's decisions: the README's **Decisions that span the whole feature**, and each story's **Decisions and non-goals**. Once the feature is closed its specs are history — `/pr` removes them before the pull request opens — and no one reads them before changing this code again, so a decision that will still bind later work is lost there. Propose an ADR for each one that is hard to reverse, surprising without context, and the result of a real trade-off; a non-goal qualifies when someone would otherwise build it later. Draft each in one to three sentences — context, decision, why — with the rejected option when it is worth remembering, and write it only with approval, into the project's ADR directory (`docs/adr/`, `docs/decisions/`, or whatever the repo uses; propose `docs/adr/` if there is none), numbered after the highest existing one. Most decisions fail one of the three tests: report this step even when it proposes nothing.
7. Then point at the next step: once the feature's stories are committed, run `/pr` in a clean context — it runs the whole suite, end-to-end included, and prepares the pull request. If this was not the feature's last open story, say so in one line instead of steps 5 to 7, naming the stories still open: the user should know these steps exist and when they will come.

## After the PR check

`/pr` runs once per feature, after its last story closes: lint and the whole suite, end-to-end included, on the branch brought up to date with the main branch. It writes `pr-check.md` in the feature folder and fixes nothing. Each finding names the story it goes to — the story whose change broke the test, not necessarily the one whose scenario the test proves. This run answers the findings that name this story; read the document whole first, since another story's finding may touch the same code.

The story is closed, but the rules of "Build it" hold as before — above all, **a scenario test is not yours to change**, whichever story it belongs to. For a failing test, decide first which case it is:

- **This story's code broke behavior another scenario still promises** — the test is right: fix the code.
- **This story's spec deliberately changed that behavior** — its decisions or scenarios say the old behavior goes, and the plan should have listed the test under **Existing tests this story changes**. Send the test, the scenario that supersedes it and the PR check's finding to the test-writer; watch it fail for the new behavior, then pass. Say in your report that the plan missed it.
- **The two specs contradict each other** — neither code nor test is wrong; the specs are. Stop and report it: an amendment is the user's.
- **A test that fails or passes depending on the run** — don't skip it or loosen it. Report it with the runs that show it.

Other findings — leftovers, a change outside the Scope — fix as in "Build it", or dispute them with a reason.

Re-verify every criterion the fix could touch, and untick any that no longer hold. Run the story's checks, plus every end-to-end test the PR check reported failing. Fill each finding's **Status** in `pr-check.md` — `fixed`, or `disputed — <reason>`, in English like the rest of the document — and edit nothing else in it. Report as after the review, then offer to commit the fix — the PR check runs on committed code — but never `pr-check.md`: it stays uncommitted, and `/pr` puts it in the pull request's body. If the fix changed more than a line or two, offer `/review US-NN` first: it is unreviewed. The next step is `/pr` again, in a clean context.
