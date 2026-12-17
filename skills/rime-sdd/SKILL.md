---
name: rime-sdd
description: Use when executing a spec with independent `## Task N` sections via fresh implementer subagents, with per-task review gates and a final whole-branch review. Subagent orchestration — each task gets a fresh implementer subagent → per-task spec + quality review → final whole-branch review. Triggers: a large rime-flow task, a spec split into multiple tasks, work that needs subagent orchestration.
---

# Subagent-Driven Development

> This skill originates from `subagent-driven-development` in [obra/superpowers](https://github.com/obra/superpowers) (MIT License). The port replaces all superpowers dependencies with rime-flow + mattpocock skills (`tdd` / `review`), and moves the working directory from `.superpowers/sdd/` to `.rime/sdd/<task-id>/` (one directory per rime task ID, so successive large tasks never overwrite each other).

Execute a spec by dispatching a fresh implementer subagent per task, a task review (spec compliance + code quality) after each, and a broad whole-branch review at the end.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh subagent per task + task review (spec + quality) + broad final review = high quality, fast iteration

**Narration:** between tool calls, narrate at most one short line — the
ledger and the tool results carry the record.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the spec without stopping. The only reasons to stop are: BLOCKED status you cannot resolve, ambiguity that genuinely prevents progress, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the spec, so execute it.

## When to Use

```dot
digraph when_to_use {
    "Have spec with ## Task N sections?" [shape=diamond];
    "Tasks mostly independent?" [shape=diamond];
    "rime-sdd" [shape=box];
    "Manual sequential execution" [shape=box];
    "grill-me to converge design first" [shape=box];

    "Have spec with ## Task N sections?" -> "Tasks mostly independent?" [label="yes"];
    "Have spec with ## Task N sections?" -> "grill-me to converge design first" [label="no"];
    "Tasks mostly independent?" -> "rime-sdd" [label="yes"];
    "Tasks mostly independent?" -> "Manual sequential execution" [label="no - tightly coupled"];
}
```

**vs. Manual execution:**
- Subagents follow TDD naturally (via the `tdd` skill)
- Fresh context per task (no confusion)
- Review checkpoints automatic (per-task gate + final whole-branch)
- Controller curates context, preserving own capacity for coordination

## The Process

**Workspace:** at skill start, take the executing rime task's id from
`.rime/tasks.json` (`#0042` → `0042`) and set it inline on every sdd script
call for the whole run, as in `SDD_SLUG=0042 scripts/task-brief …`. Never
`export` it: Bash calls do not keep variables between them, and `export`
prompts for approval. Every sdd script resolves its output directory through
`scripts/sdd-workspace` to `.rime/sdd/<slug>/`, and the progress ledger
lives there too — one directory per large task, so successive sdd runs in
the same working tree never overwrite each other's briefs, reports, or
ledger. The scripts fail loudly if the slug is missing.

**Commits:** implementer and fix subagents never commit; the controller
commits each task via `/rime-git` once its review is clean. The rule lives
in rime-flow's `dispatch.md` ("Commit Responsibility").

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task";
        "Dispatch implementer subagent (./implementer-prompt.md)" [shape=box];
        "Implementer subagent asks questions?" [shape=diamond];
        "Answer questions, provide context" [shape=box];
        "Implementer subagent implements, tests, self-reviews (no commit)" [shape=box];
        "Write review package, dispatch task reviewer subagent (./task-reviewer-prompt.md)" [shape=box];
        "Task reviewer reports spec ✅ and quality approved?" [shape=diamond];
        "Dispatch fix subagent for Critical/Important findings" [shape=box];
        "Controller commits the task via /rime-git" [shape=box];
        "Mark task complete in todo list and progress ledger" [shape=box];
    }

    "Read spec, note context and global constraints, create todos" [shape=box];
    "More tasks remain?" [shape=diamond];
    "Dispatch final whole-branch review (mattpocock: review)" [shape=box];
    "Return to rime-flow: complete task flow" [shape=box style=filled fillcolor=lightgreen];

    "Read spec, note context and global constraints, create todos" -> "Dispatch implementer subagent (./implementer-prompt.md)";
    "Dispatch implementer subagent (./implementer-prompt.md)" -> "Implementer subagent asks questions?";
    "Implementer subagent asks questions?" -> "Answer questions, provide context" [label="yes"];
    "Answer questions, provide context" -> "Dispatch implementer subagent (./implementer-prompt.md)";
    "Implementer subagent asks questions?" -> "Implementer subagent implements, tests, self-reviews (no commit)" [label="no"];
    "Implementer subagent implements, tests, self-reviews (no commit)" -> "Write review package, dispatch task reviewer subagent (./task-reviewer-prompt.md)";
    "Write review package, dispatch task reviewer subagent (./task-reviewer-prompt.md)" -> "Task reviewer reports spec ✅ and quality approved?";
    "Task reviewer reports spec ✅ and quality approved?" -> "Dispatch fix subagent for Critical/Important findings" [label="no"];
    "Dispatch fix subagent for Critical/Important findings" -> "Write review package, dispatch task reviewer subagent (./task-reviewer-prompt.md)" [label="re-review (tiered, see Review Loop Cost Rules)"];
    "Task reviewer reports spec ✅ and quality approved?" -> "Controller commits the task via /rime-git" [label="yes"];
    "Controller commits the task via /rime-git" -> "Mark task complete in todo list and progress ledger";
    "Mark task complete in todo list and progress ledger" -> "More tasks remain?";
    "More tasks remain?" -> "Dispatch implementer subagent (./implementer-prompt.md)" [label="yes"];
    "More tasks remain?" -> "Dispatch final whole-branch review (mattpocock: review)" [label="no"];
    "Dispatch final whole-branch review (mattpocock: review)" -> "Return to rime-flow: complete task flow";
}
```

## Pre-Flight Spec Review

Before dispatching Task 1, scan the spec once for conflicts:

- tasks that contradict each other or the spec's global constraints
- anything the spec explicitly mandates that the review rubric treats as a
  defect (a test that asserts nothing, verbatim duplication of a logic block)

Present everything you find to your human partner as one batched question —
each finding beside the spec text that mandates it, asking which governs —
before execution begins, not one interrupt per discovery mid-execution. If
the scan is clean, proceed without comment. The review loop remains the net
for conflicts that only emerge from implementation.

## Model Selection

Tier alignment: cheap tier → haiku, standard tier → sonnet, most capable tier → opus; the session model (fable) stays with the controller and is never dispatched to subagents. The authoritative tier table lives in rime-flow's `dispatch.md`; when the two disagree, `dispatch.md` governs.

Use the least powerful model that can handle each role to conserve cost and increase speed.

**Mechanical implementation tasks** (isolated functions, clear specs, 1-2 files): use a fast, cheap model. Most implementation tasks are mechanical when the spec is well-specified.

**Integration and judgment tasks** (multi-file coordination, pattern matching, debugging): use a standard model.

**Architecture and design tasks**: use the most capable available model.
The final whole-branch review is one of these — dispatch it on the most
capable available model, not the session default.

**Review tasks**: choose the model with the same judgment, scaled to the
diff's size, complexity, and risk. A small mechanical diff does not need the
most capable model; a subtle concurrency change does.

**Always specify the model explicitly when dispatching a subagent.** An
omitted model inherits your session's model — often the most capable and
most expensive — which silently defeats this section.

**Turn count beats token price.** Wall-clock and context cost scale with how
many turns a subagent takes, and the cheapest models routinely take 2-3× the
turns on multi-step work — costing more overall. Use a mid-tier model as the
floor for reviewers and for implementers working from prose descriptions.
When the task's spec text contains the complete code to write, the
implementation is transcription plus testing: use the cheapest tier for
that implementer. Single-file mechanical fixes also take the cheapest tier.

**Task complexity signals (implementation tasks):**
- Touches 1-2 files with a complete spec → cheap model
- Touches multiple files with integration concerns → standard model
- Requires design judgment or broad codebase understanding → most capable model

## Handling Implementer Status

Implementer subagents report one of four statuses. Handle each appropriately:

**DONE:** Generate the review package (`scripts/review-package --worktree BASE`, from this skill's directory — it prints the unique file path it wrote; BASE is the HEAD you recorded before dispatching the implementer, and the working tree was clean then, so the diff is exactly this task's uncommitted changes), then dispatch the task reviewer with the printed path. Name the reviewer when dispatching (Agent `name` parameter, e.g. `reviewer-task-N`) — it stays attached to this task for any re-review rounds (see Review Loop Cost Rules).

**DONE_WITH_CONCERNS:** The implementer completed the work but flagged doubts. Read the concerns before proceeding. If the concerns are about correctness or scope, address them before review. If they're observations (e.g., "this file is getting large"), note them and proceed to review.

**NEEDS_CONTEXT:** The implementer needs information that wasn't provided. Provide the missing context and re-dispatch.

**BLOCKED:** The implementer cannot complete the task. Assess the blocker:
1. If it's a context problem, provide more context and re-dispatch with the same model
2. If the task requires more reasoning, re-dispatch with a more capable model
3. If the task is too large, break it into smaller pieces
4. If the spec itself is wrong, escalate to the human

**Never** ignore an escalation or force the same model to retry without changes. If the implementer said it's stuck, something needs to change.

## Handling Reviewer ⚠️ Items

The task reviewer may report "⚠️ Cannot verify from diff" items — requirements
that live in unchanged code or span tasks. These do not block the rest of the
review, but you must resolve each one yourself before marking the task
complete: you hold the spec and cross-task context the reviewer
lacks. If you confirm an item is a real gap, treat it as a failed spec
review — send it back to the implementer and re-review.

## Constructing Reviewer Prompts

Per-task reviews are task-scoped gates. The broad review happens once, at the
final whole-branch review. When you fill a reviewer template:

- Do not add open-ended directives like "check all uses" or "run race tests
  if useful" without a concrete, task-specific reason
- Do not ask a reviewer to re-run tests the implementer already ran on the
  same code — the implementer's report carries the test evidence
- Do not pre-judge findings for the reviewer — never instruct a reviewer to
  ignore or not flag a specific issue. If you believe a finding would be a
  false positive, let the reviewer raise it and adjudicate it in the review
  loop. If the prompt you are writing contains "do not flag," "don't treat X
  as a defect," "at most Minor," or "the spec chose" — stop: you are
  pre-judging, usually to spare yourself a review loop.
- The global-constraints block you hand the reviewer is its attention
  lens. Copy the binding requirements verbatim from the spec: exact values,
  exact formats, and the stated relationships between components ("same
  layout as X", "matches Y"). The reviewer's template already carries the
  process rules (YAGNI, test hygiene, review method) — the constraints
  block is for what THIS project's spec demands.
- Hand the reviewer its diff as a file: run this skill's
  `scripts/review-package --worktree BASE` and pass the reviewer the file
  path it prints (or, without bash: `git add -N` any untracked files, then
  `git diff --stat BASE` and `git diff -U10 BASE` redirected to one
  uniquely named file). Per-task review runs on the uncommitted working
  tree. The output never enters your own context, and the reviewer sees
  the stat summary and full diff with context in one Read call. Use the
  BASE you recorded before dispatching the implementer.
- A dispatch prompt describes one task, not the session's history. Do not
  paste accumulated prior-task summaries ("state after Tasks 1-3") into
  later dispatches — a fresh subagent needs its task, the interfaces it
  touches, and the global constraints. Nothing else.
- Dispatch fix subagents for Critical and Important findings. Record Minor
  findings in the progress ledger as you go, and point the final
  whole-branch review at that list so it can triage which must be fixed
  before merge. A roll-up nobody reads is a silent discard.
- A finding labeled spec-mandated — or any finding that conflicts with
  what the spec's text requires — is the human's decision, like any spec
  contradiction: present the finding and the spec text, ask which governs.
  Do not dismiss the finding because the spec mandates it, and do not
  dispatch a fix that contradicts the spec without asking.
- The final whole-branch review uses the `review` skill (mattpocock): run
  `scripts/review-package MERGE_BASE HEAD` (MERGE_BASE = the commit the
  branch started from, e.g. `git merge-base main HEAD`; by then every task
  is committed) and include the
  printed path in the final review dispatch, so the final reviewer reads
  one file instead of re-deriving the branch diff with git commands.
- Every fix dispatch carries the implementer contract (no commits
  included): the fix subagent re-runs the tests covering its change and reports the results. Name the
  covering test files in the dispatch — a one-line fix does not need the
  whole suite. Before sending the re-review (to the same reviewer, via
  SendMessage), confirm the fix report contains the covering tests, the
  command run, and the output; send the re-review once all three are
  present.
- If the final whole-branch review returns findings, dispatch ONE fix
  subagent with the complete findings list — not one fixer per finding.
  Per-finding fixers each rebuild context and re-run suites; a real
  session's final-review fix wave cost more than all its tasks combined.

## Review Loop Cost Rules

The review loop is the largest fixed cost of this skill. The authoritative
cost model lives in rime-flow's `dispatch.md` ("Review Cost Model"); these
are its operational rules here:

- **Persistent reviewer per task.** Fresh-per-task exists to prevent
  implementation-context pollution, so it binds implementers only. The
  task reviewer is the opposite: dispatch it once per task with a stable
  name (Agent `name` parameter, e.g. `reviewer-task-N`) and run every
  re-review round through SendMessage to that same reviewer — its hot
  context already holds the brief, report, and original diff, so each
  round hands over a refreshed review package
  (`scripts/review-package --worktree BASE` again — same BASE, a new
  uniquely named file) and the updated report file; the reviewer judges
  only what the fixes touched. Dispose of the reviewer
  when the task completes; the next task gets a fresh one — never reuse a
  reviewer across tasks.
- **Tiered re-review.** The re-review channel depends on the most severe
  finding the fix wave addressed. If the wave fixed any Critical or
  Important finding → full reviewer re-review. If the wave contains only
  Minor, comment-only, or test-only changes → the controller verifies by
  reading the fix changes itself (the fix report's changed files, via
  `git diff BASE -- <files>`), confirming each finding is addressed, and
  noting that in the ledger — no subagent round. The downgrade lowers the
  channel, never the bar: a finding the controller's read shows unaddressed
  is a failed review — dispatch another fix. The tier applies to re-reviews
  only; the first review of a task is always the full gate.
- **Verdict in the final message, every round.** A reviewer reply that
  ends without the full report — going idle, sending an acknowledgement,
  narrating progress — is a non-answer, not an approval. Re-prompt the
  same reviewer for the verdict and do not dispatch fixes or mark the
  task complete until the report arrives. If one re-prompt still yields
  no report, treat the reviewer as dead: dispatch a fresh named reviewer
  with the original inputs.
- **Batch auxiliary reviews.** Language/documentation reviews (copy
  audits, rime-prose, etc.) do not run per commit or per review round —
  run them once over the task's whole diff at task wrap-up, before the
  controller's commit.

## File Handoffs

Everything you paste into a dispatch prompt — and everything a subagent
prints back — stays resident in your context for the rest of the session
and is re-read on every later turn. Hand artifacts over as files:

- **Task brief:** before dispatching an implementer, run this skill's
  `scripts/task-brief SPEC_FILE N` — it extracts the task's full text to a
  uniquely named file and prints the path. Compose the dispatch so the
  brief stays the single source of requirements. Your dispatch should
  contain: (1) one line on where this task fits in the project; (2) the
  brief path, introduced as "read this first — it is your requirements,
  with the exact values to use verbatim"; (3) interfaces and decisions
  from earlier tasks that the brief cannot know; (4) your resolution of
  any ambiguity you noticed in the brief; (5) the report-file path and
  report contract. Exact values (numbers, magic strings, signatures, test
  cases) appear only in the brief.
- **Report file:** name the implementer's report file after the brief
  (brief `…/task-N-brief.md` → report `…/task-N-report.md`) and put it in
  the dispatch prompt. The implementer writes the full report there and
  returns only status, files changed, a one-line test summary, and concerns.
- **Reviewer inputs:** the task reviewer gets three paths — the same brief
  file, the report file, and the review package — plus the global
  constraints that bind the task.
- Fix dispatches append their fix report (with test results) to the same
  report file and return a short summary; re-reviews read the updated file.

## Durable Progress

Conversation memory does not survive compaction. In real sessions,
controllers that lost their place have re-dispatched entire completed task
sequences — the single most expensive failure observed. Track progress in
a ledger file, not only in todos.

- At skill start, check for a ledger:
  `cat "$(git rev-parse --show-toplevel)/.rime/sdd/<slug>/progress.md"`
  (the task id, e.g. `.rime/sdd/0042/progress.md`).
  Tasks listed there as complete are DONE — do not re-dispatch them; resume
  at the first task not marked complete. The per-task-id directory means a
  leftover ledger from a different large task can never masquerade as this
  run's progress.
- When a task's review comes back clean, commit the task via `/rime-git`
  (see Commit Responsibility in rime-flow's `dispatch.md` — this must happen
  before the next implementer is dispatched), then append one line to the
  ledger in the same message as your other bookkeeping:
  `Task N: complete (commits <base7>..<head7>, review clean)` — BASE is the
  HEAD you recorded before dispatch, head is the HEAD after your commit.
- The ledger is your recovery map: the commits it names exist in git even
  when your context no longer remembers creating them. After compaction,
  trust the ledger and `git log` over your own recollection. If the ledger's
  last task is complete but the working tree has uncommitted changes, they
  belong to the next task in flight (implemented, not yet reviewed or
  committed) — do not re-dispatch from scratch; review them against the
  HEAD recorded at that task's start (the ledger's last head7).
- `git clean -fdx` will destroy the ledger (it's git-ignored scratch); if
  that happens, recover from `git log`.

## Prompt Templates

- [implementer-prompt.md](implementer-prompt.md) - Dispatch implementer subagent
- [task-reviewer-prompt.md](task-reviewer-prompt.md) - Dispatch task reviewer subagent (spec compliance + code quality)
- Final whole-branch review: use mattpocock's `review` skill (two-axis: Standards + Spec, parallel sub-agents)

## Example Workflow

```
You: I'm using Subagent-Driven Development to execute this spec.

[Read spec file once: docs/specs/2026-01-15-feature-design.md]
[Create todos for all ## Task N sections]

Task 1: Hook installation script

[Run task-brief for Task 1; dispatch implementer with brief + report paths + context]

Implementer: "Before I begin - should the hook be installed at user or system level?"

You: "User level (~/.config/rime/hooks/)"

Implementer: "Got it. Implementing now..."
[Later] Implementer:
  - Implemented install-hook command
  - Added tests, 5/5 passing
  - Self-review: Found I missed --force flag, added it

[Run review-package --worktree, dispatch task reviewer with the printed path]
Task reviewer: Spec ✅ - all requirements met, nothing extra.
  Strengths: Good test coverage, clean. Issues: None. Task quality: Approved.

[Commit Task 1 via /rime-git, mark Task 1 complete]

Task 2: Recovery modes

[Run task-brief for Task 2; dispatch implementer with brief + report paths + context]

Implementer: [No questions, proceeds]
Implementer:
  - Added verify/repair modes
  - 8/8 tests passing
  - Self-review: All good

[Run review-package --worktree, dispatch task reviewer with the printed path]
Task reviewer: Spec ❌:
  - Missing: Progress reporting (spec says "report every 100 items")
  - Extra: Added --json flag (not requested)
  Issues (Important): Magic number (100)

[Dispatch fix subagent with all findings]
Fixer: Removed --json flag, added progress reporting, extracted PROGRESS_INTERVAL constant

[Task reviewer reviews again]
Task reviewer: Spec ✅. Task quality: Approved.

[Commit Task 2 via /rime-git, mark Task 2 complete]

...

[After all tasks]
[Dispatch final whole-branch review via mattpocock: review]
Final reviewer: Standards ✅, Spec ✅ — all requirements met, ready to merge

[Return to rime-flow: complete task flow — wrap-up commit for anything still uncommitted → verification checklist (persist to the spec's verification section first, then present) → user verify → backfill verification results → commit gate → done + completedAt + commits in the same write]
Done!
```

## Advantages

**vs. Manual execution:**
- Subagents follow TDD naturally (via `tdd` skill)
- Fresh context per task (no confusion)
- Subagent can ask questions (before AND during work)

**Efficiency gains:**
- Controller curates exactly what context is needed; bulk artifacts move
  as files, not pasted text
- Subagent gets complete information upfront
- Questions surfaced before work begins (not after)

**Quality gates:**
- Self-review catches issues before handoff
- Task review carries two verdicts: spec compliance and code quality
- Review loops ensure fixes actually work
- Spec compliance prevents over/under-building
- Code quality ensures implementation is well-built

**Cost:**
- More subagent invocations (implementer + reviewer per task)
- Controller does more prep work (extracting all tasks upfront)
- Review loops add iterations
- But catches issues early (cheaper than debugging later)

## Red Flags

**Never:**
- Start implementation on main/master branch without explicit user consent
- Skip task review, or accept a report missing either verdict (spec compliance AND task quality are both required)
- Proceed with unfixed issues
- Dispatch multiple implementation subagents in parallel (conflicts)
- Make a subagent read the whole spec file (hand it its task brief —
  `scripts/task-brief` — instead)
- Skip scene-setting context (subagent needs to understand where task fits)
- Ignore subagent questions (answer before letting them proceed)
- Accept "close enough" on spec compliance (reviewer found spec issues = not done)
- Skip review loops (every fix wave gets verified — by reviewer or by the
  downgraded controller-read channel, never by nothing)
- Accept a reviewer round whose final message lacks the verdict report
  (idle or an acknowledgement ≠ review) — re-prompt for the report
- Dispatch a fresh reviewer for a re-review while the task's named
  reviewer is still alive — continue it via SendMessage
- Let implementer self-review replace actual review (both are needed)
- Tell a reviewer what not to flag, or pre-rate a finding's severity in the
  dispatch prompt ("treat it as Minor at most") — the spec's example code is
  a starting point, not evidence that its weaknesses were chosen
- Dispatch a task reviewer without a diff file — generate it first
  (`scripts/review-package --worktree BASE`) and name the printed path in
  the prompt
- Move to next task while the review has open Critical/Important issues
- Dispatch the next implementer before committing the previous task — its
  BASE must be a real commit
- Let an implementer or fix subagent commit — the controller commits, via
  `/rime-git`
- Re-dispatch a task the progress ledger already marks complete — check
  the ledger (and `git log`) after any compaction or resume

**If subagent asks questions:**
- Answer clearly and completely
- Provide additional context if needed
- Don't rush them into implementation

**If reviewer finds issues:**
- Implementer (same subagent) fixes them
- Re-review — channel per Review Loop Cost Rules
- Repeat until approved
- Don't skip the re-review

**If subagent fails task:**
- Dispatch fix subagent with specific instructions
- Don't try to fix manually (context pollution)

## Integration

**Upstream (provided by rime-flow):**
- **rime-flow spec + subtasks** — once the spec is finalized, the execution steps are written as `## Task N` sections and become this skill's input; subtasks are tracked in tasks.json

**Skills this skill calls:**
- **`tdd`** (mattpocock) — implementer subagents follow TDD
- **`review`** (mattpocock) — final whole-branch review (two-axis parallel sub-agents: Standards + Spec)

**Downstream (rime-flow takes over):**
- After all tasks complete, return to rime-flow's "Completing a task" flow (wrap-up commit for anything still uncommitted → persist the verification checklist to the spec's verification section first, then present → user verifies → backfill verification results → commit gate → done + completedAt + commits in the same write)
- Commits are the controller's alone and go through `/rime-git`; the rule lives in rime-flow's `dispatch.md` ("Commit Responsibility")
