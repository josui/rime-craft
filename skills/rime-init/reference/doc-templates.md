# Documentation Templates

Templates and writing notes for each document type. Consult the relevant file as needed.

## Common Documents

| Template | Description |
|------|------|
| [template-prd.md](template-prd.md) | PRD — current-phase requirements, ID tracking |
| [template-archive.md](template-archive.md) | Archive — archive of completed features |
| [template-cautions.md](template-cautions.md) | Pitfall log, key constraints |

## Additional for Dev Projects

| Template | Description |
|------|------|
| [template-techstack.md](template-techstack.md) | Tech stack choices, project structure, phase plan |
| [template-interaction.md](template-interaction.md) | Interaction design, page states, operation flows |
| [template-schema.md](template-schema.md) | Data structure definitions |

## Design Phase (spec)

Medium / large tasks produce a spec after grill convergence, locking down conclusions + boundaries (rationale and rejected options go to the decision record, see below):

Free-form Markdown — conclusions + interaction + boundaries, placed in `specs/` alongside Claude Code's `plansDirectory` (default `docs/specs/*.md`). A UI spec links the approved frames on the design canvas and holds the edge-state table (rime-flow › "Settle requirements on mockups").

Decision record → `docs/decisions/YYYY-MM-DD-<topic>.md` (sibling of `specs/`), free-form Markdown with a decision point / conclusion / rationale & rejected options table; never fed to implementers.
