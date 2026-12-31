# Handoff status

The ledger for the paired work is `../LFTP4WIN/docs/dev/STATUS.md`, and the backlog is `../LFTP4WIN/docs/dev/BACKLOG.md`. Read those first. This file holds only what is particular to the skeleton.

- **Nothing starts until the owner says so.** The owner said this on 2026-12-29.
- **Workflow:** the `feature-dev` plugin, one backlog item at a time, since 2026-12-29. The superpowers workflow is archived in `docs/dev/archive/superpowers/`.
- **Active branch:** `modernise`, local only, paired with `modernise` in `../LFTP4WIN`. Not pushed: `pre-push` refuses until the owner runs `git config userdocs.allowPush true`.

## Current state

- **Last completed:** the installer's item 2, a check that an older install still works. It is the `compat` gate here, and changed no file that ships.
- **Next:** see the installer's ledger.
- **Latest verification:** 2026-12-31, with the installer's item 2: `install` (52 of 52 checks), `compat` (72 of 72) and `actions` pass. `git archive` holds nothing under `docs/dev`.

## Completed milestones

None yet.
