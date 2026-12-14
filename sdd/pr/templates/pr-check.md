# <Feature name> — PR check

[← Feature](README.md)

| | |
|---|---|
| **Round** | <1, 2, …> — <YYYY-MM-DD> |
| **Branch** | `<branch>` at `<commit>` |
| **Checked against** | `<main branch>` at `<commit>` — <up to date \| merged in \| rebased onto> |
| **Stories** | <US-01 … US-NN, all closed> |
| **Verdict** | ready for the pull request \| back to build — <N> blocking |

> The PR check writes the findings; build fills **Status** when it answers them,
> and the next round checks them. Nothing else in this document is edited by
> build.

---

## Lint and tests

<Every level, end-to-end whole. Failures with their output, and whether each
failed again when run alone.>

| Level | Command | Result |
|---|---|---|
| lint | `<command>` | pass \| <N> errors |
| <unit \| integration \| end-to-end> | `<command>` | <passed / total> |

---

## Findings

<Blocking first. The test or file, what is wrong, the evidence, and the story
it goes to — the one whose change broke it. One sentence of fix at most.>

### Blocking

| # | Where | Finding | Scenario it proves | Goes to | Status |
|---|---|---|---|---|---|
| B1 | `<test or path>` | <what fails, and the evidence: output, the commit `bisect` found> | <feat-NN: scenario title \| none> | <US-NN> | open \| fixed \| disputed — <build's reason> |

### Should fix

| # | Where | Finding | Goes to | Status |
|---|---|---|---|---|
| S1 | | | | |

### Notes

<For the user: flaky tests, failures that predate the feature, problems outside
it.>

- **N1** — <…>

### Spec problems

<Two specs that contradict each other. Possible amendments for the user — never
fixed by the PR check or build on their own.>

- **P1** — <both scenarios, quoted; why they cannot both hold>.

---

## Previous round

<Second round onwards: each earlier finding, resolved (with evidence), still
open, or disputed — and, for a dispute the check still holds, that it goes to
the user.>

| # | Status now | Evidence |
|---|---|---|
| | | |
