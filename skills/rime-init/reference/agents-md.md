# AGENTS.md + local.md Generation Guide & Templates

This file has two parts: the **generation guide** (instructs rime-init step A2 on how to generate the project instruction files) and the **template body** (the content of the generated artifacts).

---

## Generation Guide

### Pre-check

The rime workflow depends on the following external skills (mattpocock/skills, MIT License); if not installed, the corresponding capability is degraded:

| External skill | Purpose | Impact if missing |
|------------|------|----------|
| `grill-me` / `grill-with-docs` | Converging medium / large task design | Degrades to plain conversational design, no structured interrogation |
| `tdd` | rime-sdd implementer follows TDD | rime-sdd's subagent has no TDD constraint |
| `review` | rime-sdd final whole-branch review (Standards + Spec axes) | large tasks lack a final quality gate |

- Detection method: check whether a skill of the same name exists in the skill install locations (`~/.agents/skills/`, the project's `.agents/skills/`, or the relevant tool's skill directory)
- If not installed, remind the user: the capabilities above will be degraded, and can be installed from [mattpocock/skills](https://github.com/mattpocock/skills)
- After the reminder, continue generating the full template (external skills can be installed anytime — it doesn't affect the template content)

### File Roles

Tell the user how the two files split (this is a statement, not a question):

| File | Git | Content | Must not contain |
|------|-----|---------|------------------|
| `AGENTS.md` | Tracked — shared with the team and read by other coding tools | Team-shared project rules: domain rules, safety rules, editing constraints, code-comment and UI-copy language | The rime workflow, rime skill names, the AI communication language, references to `docs/`, `.rime/`, or task IDs |
| `.claude/rules/local.md` | Gitignored — personal | The personal rime working rules: task tiers, Evidence First, Rime Alignment, Git via `/rime-git`, no EnterPlanMode, the ban on referencing untracked assets, verification method, skill usage, Document Map, AI communication language | References to `AGENTS.md` |

Claude Code loads `.claude/rules/*.md` files without `paths` frontmatter at session start, alongside AGENTS.md (or CLAUDE.md).

Never create a root `CLAUDE.local.md`: its presence disables AGENTS.md auto-loading.

### Optional Interaction

Present the following options all at once; the user answers each one or skips. Unanswered items aren't written.

**Language settings** (three independent options)

- AI communication language → `local.md`
- Code comment language → `AGENTS.md`
- Default UI copy language → `AGENTS.md`

**Verification method** → `local.md`

- a) The user manages the dev server manually; the AI neither starts it nor verifies
- b) The AI may start the dev server and verify on its own
- c) Use agent-browser for browser-based verification

**Project rules** → `AGENTS.md`: ask whether there are domain rules, safety rules, or editing constraints the team should share (e.g. "never edit generated files under `src/gen/`", "money amounts are integers in cents").

### Automatic Tech-Stack Skill Mapping

During init, automatically detect the project's tech stack and write the matching skill rules into `local.md`.
Detection method: scan package.json dependencies + project config files (e.g. tailwind.config.*, tsconfig.json). Content projects (no package.json) skip this step.

| Detection condition | Content written |
|----------|----------|
| TypeScript / JavaScript | `JS/TS development follows the rime-js skill` |
| CSS / Tailwind | `CSS architecture follows the rime-css skill` |
| React | `React component development follows the rime-react skill` |
| Has a UI (HTML/CSS/JSX/TSX) | The UI rules block below, written as a `### UI` section |

UI rules block:

- Use existing design tokens (CSS custom properties / Tailwind config / theme files); never hardcode color, spacing, or font-size values
- Reuse existing components before building new ones
- Follow the project's spacing scale, type hierarchy, and breakpoints; don't invent values
- Use only palette colors; ask before adding a new one

> When adding a new rime skill, update this mapping table accordingly.

### Loading AGENTS.md in Claude Code

Claude Code reads AGENTS.md directly only when **both** hold:

1. `claude --version` reports **2.1.281 or later** (2.1.277 added AGENTS.md support; Bedrock, Vertex AI, Foundry, LLM gateways, and telemetry-disabled sessions need 2.1.281). Compare numerically per segment (e.g. `sort -V`), not as strings.
2. No `CLAUDE.md`, `.claude/CLAUDE.md`, or `CLAUDE.local.md` exists in the project root or any directory above it. `~/.claude/CLAUDE.md` doesn't count.

`.claude/rules/*.md` keeps loading either way.

Decide per case:

| Situation | Action |
|-----------|--------|
| Both conditions hold | Create no `CLAUDE.md` and no `CLAUDE.local.md` |
| Version below 2.1.281 | Bridge (below) |
| Project root has `CLAUDE.md` or `.claude/CLAUDE.md` with the user's content | Make sure that file's first line is `@AGENTS.md` (skip if already present); never touch the rest |
| Project root `CLAUDE.md` contains only `@AGENTS.md` | If the version is ≥ 2.1.281 and no other blocking file exists, tell the user it can be deleted (don't delete it yourself); otherwise keep it |
| Project root has `CLAUDE.local.md` | Tell the user it disables AGENTS.md auto-loading and propose moving its content into `.claude/rules/local.md`; if they keep it, bridge |
| A blocking file sits in a directory above the project | Don't touch it; tell the user, and bridge |

**Bridge**: a project-root `CLAUDE.md` whose first line is `@AGENTS.md` — create it, or prepend the line to an existing file. Import syntax, not a symlink (Windows symlinks need admin/developer mode). Track it in git together with AGENTS.md; keeping the import never makes Claude read AGENTS.md twice.

### Document Map

Generate a "Documents" section at the bottom of `local.md` pointing to the `docs/` documents, giving the agent a single entry point:

- **List only the documents actually created** (whatever A5 created, list those; skip the rest)
- A flat list, one line per document: `- [type](relative path) — one-sentence purpose`
- Write this in **after A5 creates the docs/ documents** (docs don't exist yet when A2 generates local.md)

---

## Template Body

### AGENTS.md

Write only the sections that have content. If the user provides nothing, create the file with the heading and the three rule sections left empty as a skeleton for the team.

```markdown
# AGENTS.md

## Language

- Code comments: Japanese
- UI copy: Japanese, with technical terms kept in English

## Domain Rules

- Money amounts are integers in cents; never use floats

## Safety

- Never commit `.env*` files

## Editing Constraints

- Files under `src/gen/` are generated; edit the schema and regenerate instead
```

### .claude/rules/local.md

**Fixed content (all rime projects):**

```markdown
# Local Rules

## Task Execution Mode

All tasks are managed through the rime-flow lifecycle. Use `/rime-dashboard` to check progress.
Execute by complexity tier:

| Tier | Scenario | Approach |
|------|------|------|
| small | Single-file changes, small bugs | Just do it, no discussion |
| medium | Clear goal but path needs confirming | grill-me converges the design → spec → subtasks, iterate while implementing |
| large | Multi-file changes, new features, architecture changes, tech selection | grill-me converges the design → spec (with `## Task N` sections) → rime-sdd orchestrates execution |

**Settle requirements on mockups**: the PRD and interaction design start as drafts. In a project with a UI, show mockups early and settle requirements while reviewing them; changes they surface are normal iteration — ask the user → record the decision → update the PRD and interaction design.

### Evidence First

Don't guess by reasoning — get the facts before acting.

| Scenario | Anti-pattern | Correct behavior |
|------|--------|---------|
| Unsure how an API / library works | Try parameter combinations in context | Check local docs → curl the actual response → context7 / web search |
| Hit a bug / unexpected behavior | Patch based on local code alone | Trace the overall flow first, add console.log to localize it, get the actual value before fixing |
| Two attempts in a row have failed | Keep retrying with different parameters | Stop and search the error message or a proven approach |
| Need to implement a common pattern | Write it from scratch | Check first whether a proven library / pattern exists |

Not applicable to: pure business logic, project-specific domain knowledge (scenarios with no external reference to search for).

After a change is complete, review the changed scope and clean up leftover debug code and dead logic.

### Rime Alignment Rules

Execution must stay in sync with tasks.json:
- Once a spec is finalized, map its execution steps onto tasks.json subtasks (add/split)
- Update a subtask's status as soon as it's completed
- Confirm the task status is `doing` before starting execution
- Write the verification checklist into the spec's verification section first, then present it to the user (medium / large)
- Before marking `done`, pass the commit gate: every change for this task is committed and there's a new commit (HEAD ≠ commitFrom; exempt for non-git projects); `completedAt` / `commits` are written in the same write as status; no backfilling after done — rework opens a new task
- If a task is found to need adjustment during execution (complexity change, needs splitting), update tasks.json immediately before continuing

## Git

Commit uniformly via `/rime-git`.

## Constraints

- Don't use EnterPlanMode (complex tasks go through grill-me → spec → rime-sdd)
- **Ban on Referencing Untracked Assets**: `.rime/` is untracked and `docs/` is untracked by default, so code comments, commit messages, and tracked markdown must not contain task IDs (`#0001`), caution IDs (`C-001`), or paths under `docs/` — to someone who clones the repo, these are dead links to nothing. Comments must be self-contained: write the "why" directly into the comment instead of pointing at the board. `// see #0012` ✗ → `// this endpoint returns null instead of [] for an empty array` ✓
```

**Dynamic content (generated from detection/interaction results; not written if skipped or unmatched):**

```markdown
## Language

- AI communication: Chinese

## Verification

- The user manages the dev server manually; the AI neither starts it nor verifies

## Skill Usage

### CSS
- CSS architecture follows the `rime-css` skill

### React
- Run `react-doctor` when finishing a feature, fixing a bug, or reviewing
- Follow the `rime-react` skill when writing/refactoring components

### UI
- Use existing design tokens (CSS custom properties / Tailwind config / theme files); never hardcode color, spacing, or font-size values
- Reuse existing components before building new ones
- Follow the project's spacing scale, type hierarchy, and breakpoints; don't invent values
- Use only palette colors; ask before adding a new one

## Documents

- [prd](docs/myapp-prd.md) — Product positioning and feature plan
- [techstack](docs/myapp-techstack.md) — Tech stack choices and project structure
```

### CLAUDE.md (Bridge Only)

Only when [Loading AGENTS.md in Claude Code](#loading-agentsmd-in-claude-code) calls for a bridge. New file content, or the line prepended to an existing file:

```markdown
@AGENTS.md
```
