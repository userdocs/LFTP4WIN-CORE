# Handoff status

The ledger for the paired work is `../LFTP4WIN/docs/dev/STATUS.md`, and the backlog is `../LFTP4WIN/docs/dev/BACKLOG.md`. Read those first. This file holds only what is particular to the skeleton.

- **Nothing starts until the owner says so.** The owner said this on 2026-12-29.
- **Workflow:** the `feature-dev` plugin, one backlog item at a time, since 2026-12-29. The superpowers workflow is archived in `docs/dev/archive/superpowers/`.
- **Active branch:** `modernise`, paired with `modernise` in `../LFTP4WIN`. Pushed to GitHub since 2027-01-01, when the owner allowed it. `master` is not pushed to.
- **Nothing is run on the owner's PC: use GitHub Actions.** See the installer's ledger.

## Current state

- **In hand:** the installer's item 4. `system/.core-cleanup` writes `system/etc/nsswitch.conf` at every start: the user inside Cygwin is the Windows account, and its home is the `home` of the install.
- **Last completed:** the installer's item 3, the installer in current PowerShell. Here it changed only the workflow's time limit, and no file that ships.
- **Next:** see the installer's ledger.
- **Latest verification:** 2026-12-31, with the installer's item 3: `install` (60 of 60 checks), `compat` (72 of 72) and `actions` pass. `git archive` holds nothing under `docs/dev`.

## Completed milestones

None yet.
