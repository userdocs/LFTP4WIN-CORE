# Archive: the superpowers workflow

Archived on 2026-12-29, when the owner replaced the superpowers workflow with the `feature-dev` plugin. Nothing here is followed any more. The design and the plan for the paired work are archived in the installer repository, in `../LFTP4WIN/docs/dev/archive/superpowers/`.

| File | What it was | What it is now |
| :--- | :--- | :--- |
| `STATUS.md` | The skeleton's handoff ledger as it stood at the archive. | Replaced by `docs/dev/STATUS.md`. |
| `agents/lftp4win-core-implementer.md`, `agents/lftp4win-core-reviewer.md` | The agents that built and reviewed one plan task each. They were in `.claude/agents/`. | Not loaded. feature-dev brings its own agents, and the main session writes the code. |

Changed in place, not moved, so the earlier text is in Git history at commit `b41ba1f`:

- `AGENTS.md` and `CLAUDE.md`
- `.agents/skills/lftp4win-core-dev-workflow/SKILL.md`
- `tools/dev/verify.ps1`, `.gitignore` and `.gitattributes`: gate logs moved from `.superpowers/verify/` to `.verify/`, and `/docs/dev` is left out of the zip in place of `/docs/superpowers`

Kept as they were, because they do not belong to superpowers: the owner-only Git hooks, the gates and the GitHub Actions check.
