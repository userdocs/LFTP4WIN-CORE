# LFTP4WIN-CORE: agent instructions

## 1. Project goal

The skeleton that `userdocs/LFTP4WIN` unpacks over a portable Cygwin install: WinSCP, kitty, ConEmu and Notepad++ with their settings, the lftp scripts and WinSCP extensions, and the default home folder. The zip archive of `master` is what every install and every update downloads, so whatever is tracked here ships to users unless `.gitattributes` marks it `export-ignore`.

- **Workflow:** the `feature-dev` plugin, one backlog item at a time (section 4). **Nothing starts until the owner says so.**
- **Backlog:** `../LFTP4WIN/docs/dev/BACKLOG.md`
- **Handoff ledger:** `docs/dev/STATUS.md`
- **Archive:** `docs/dev/archive/superpowers/` here, and the earlier workflow's design and plan in `../LFTP4WIN/docs/dev/archive/superpowers/`. The design is still the requirement for milestone 1 of the backlog. The plan is not followed.
- **Workflow skill:** `.agents/skills/lftp4win-core-dev-workflow/SKILL.md` (Claude reaches it through `.claude/skills/lftp4win-core-dev-workflow/SKILL.md`)

## 2. Non-negotiable rules

1. **Git authorship (`userdocs` only).**
   - Every commit is authored and committed as `userdocs <16525024+userdocs@users.noreply.github.com>`. No other account commits or pushes here.
   - The hooks in `tools/dev/hooks/` enforce this. A fresh clone needs `pwsh tools/dev/install-hooks.ps1` once. Never use `--no-verify`, and never change the identity to get past a hook.
   - Before a `gh` command, use the owner's token for that command only: `$env:GH_TOKEN = gh auth token -u userdocs`. Do not switch the active `gh` account.
2. **No pushes until the owner says so.** `origin` is `userdocs/LFTP4WIN-CORE`, a public repository whose `master` is live: every install and every update downloads its zip archive. Never push to `master`, change the remotes or open a pull request unless the owner asks. `pre-push` refuses every push until the owner runs `git config userdocs.allowPush true`.
3. **Files are stored exactly as they are on disk** (`* -text` in `.gitattributes`), so Git converts nothing. Scripts that bash reads use LF, batch files use CRLF, and files under `system/applications/` stay as their application ships them. New text files use LF. Do not change the line endings of a file you are not otherwise changing.
4. **No secrets or private source material in Git.** Keep signing keys, tokens and `reference-materials/` out of commits.
5. **Test first.** Write the failing test, then the code. Never claim a result without having run the gate.
6. **Versions and documentation come from the live source, never from memory or a cache.** This matters most for GitHub.
   - Before writing or changing a version number, look up the newest release now, in the package's own registry or with `gh api repos/<owner>/<repo>/releases/latest`. For a GitHub Action, run `pwsh tools/dev/check-actions.ps1` after writing it: a refusal names the newest version.
   - Before writing or changing anything under `.github/`, read the current page on `docs.github.com` for the settings you use, and use only runner labels that [runner-images](https://github.com/actions/runner-images) lists as current.
   - Documentation servers such as Context7 answer from their own index. Use them to find things, then confirm versions, options and deprecations at the source.
   - Every GitHub Action must be at its newest release. `tools/dev/check-actions.ps1` asks GitHub on every commit that touches a workflow, on every push and in the gates, and fails on an old one. A `SKIP` line means it could not tell, so look that action up yourself. It cannot see runner labels or settings, so read the build's warnings too and fix them.

### Skeleton rules

- Work on `modernise`, not `master`.
- **This repository is half of a pair.** The other half is `userdocs/LFTP4WIN`, the installer, checked out beside this one as `../LFTP4WIN` and on a branch with the same name. Work that spans both is designed, planned and tracked there, in `../LFTP4WIN/docs/dev/`. `docs/dev/STATUS.md` here holds only what is particular to the skeleton.
- **Installs already in use fetch `master` of both repositories.** Their updater was written when they were installed and is never replaced, so a change must keep working with an older `LFTP4WIN-updater.cmd` and with the installer's `master`.
- **Every tracked file ships to users.** A file that is not for them gets an `export-ignore` line in `.gitattributes` and an entry in the "absent" list of `../LFTP4WIN/tests/Test-Install.ps1`.
- **Three files steer an update.** `system/.core-update-excludes` lists what an update must not overwrite: add any new file that holds a user's settings. `system/.core-cleanup` deletes what earlier versions shipped: add a file there when you remove or rename it. It also writes `system/etc/nsswitch.conf` and `system/etc/fstab` at every start, because the start scripts of installs in use run it and nothing else of ours. Those lines are also in the installer, whose tests compare them; the text of `fstab` is in `system/etc/fstab` as well. After a run of Cygwin's setup it resets the permissions, with `Reset-Permission`, which is the same text as in the installer and which `help/troubleshooting - ownership.cmd` takes from there. After a move it puts the download folder and the Windows task of `lftpsync` right. `system/.install-place`, which is made on the PC, tells it when. `system/.core-update-requirements` is the Cygwin package list an update installs.
- `system/applications/` holds other projects' programs. Update one by replacing it with its upstream release. Edit only the settings files this project owns.
- **The WinSCP layer is not changed.** The owner set this on 2026-12-30. The work in hand is the installer, how the skeleton is unpacked, and the Cygwin environment an install ends with. On top of that environment sit the WinSCP custom commands and the scripts they run, which drive lftp and the ssh tools for the user. They must keep working as they do today.
  - The layer is: `system/applications/winscp/*.WinSCPextension.sh`, `system/applications/winscp/winscp_vscode`, `system/applications/winscp/WinSCP.ini`, everything in `system/scripts/`, and `home/extensions/`.
  - Do not edit a file of the layer unless the owner has agreed to that change by name.
  - A change to the environment must leave what the layer reads from it as it is: variables, paths, mount points, the user name and the home folder. Find what the layer reads before making the change.
  - If you cannot tell what a script needs, leave the thing it might need alone and ask the owner.

## 3. Commands

```powershell
pwsh ../LFTP4WIN/tests/Test-Install.ps1 -CorePath .         # a real install into a temp folder
pwsh ../LFTP4WIN/tests/Test-Install.ps1 -CorePath . -Keep   # the same, keeping the install to look at
pwsh ../LFTP4WIN/tests/Test-Compat.ps1 -CorePath .          # an older install, updated to this skeleton
```

**One install at a time.** Both tests above make a real install. Never start a second one, or the `install` or `compat` gate of the installer repository, while one is running: run the two repositories' gates one after the other. The tests hold a lock for this, so a second one waits for the first and then runs.

The tests live in the installer repository, which must be checked out beside this one, and need a connection to download Cygwin. A Cygwin setup window opens while each runs, for about five minutes. They take the tracked files here as they are on disk, so a new file must be added with `git add` to be included.

`.github/workflows/test-install.yml` runs the same two tests, each on a Windows runner of its own, here and in the installer repository, each with the other's branch of the same name when there is one, else `master`.

### Verification gates

```powershell
pwsh tools/dev/verify.ps1             # every gate
pwsh tools/dev/verify.ps1 actions     # any subset, while iterating
```

Gates are listed in `tools/dev/gates.json`: `install` and `compat` run the two tests above, one after the other, and `actions`, which checks GitHub Actions, is always added. The script runs them in parallel, prints one `PASS`/`FAIL` line each with the end of any failing log, and writes full logs to `.verify/<gate>.log`.

**Output discipline:** never stream raw build output into an agent's context. Search the log instead.

## 4. Handoff between agents (Gemini and Claude)

Gemini reads this file through `.gemini/settings.json`. Claude Code reads it through `CLAUDE.md`, which also loads `STATUS.md`. Both get the same MCP servers (`.mcp.json` and `.gemini/settings.json`; change them together).

- **At session start:** read `docs/dev/STATUS.md` for the item in hand, its phase, the decisions made for it and the last verification.
- **On every commit of an item:**
  1. Run the gates. Check `git status` for unintended changes.
  2. Update `STATUS.md`: the item, its phase, one-line gate result, what comes next. Keep it short, because it loads into every session.
  3. When the item is finished, tick it in the backlog.
  4. Commit as `userdocs`.

### How work is done: feature-dev

Every item of `../LFTP4WIN/docs/dev/BACKLOG.md` goes through the seven phases of the `feature-dev` plugin, in order: discovery, exploration of the code, questions to the owner, architecture, implementation, review, summary. Claude Code runs it with `/feature-dev:feature-dev`. An agent without the plugin follows the same phases by hand.

- **The owner's word is needed four times:** to start an item, to choose the approach at the end of phase 4, to begin implementation in phase 5, and to decide what happens to the findings of phase 6. Stop and ask at each. An earlier yes does not carry over to the next.
- **The plugin's agents only read.** The session that runs the item writes the code, runs the gates and commits, under the rules in section 2.
- **Do not ask again what is already decided.** A backlog item names the sections of the approved design that settle it.
- **Do not use the superpowers skills here** (brainstorming, writing plans, subagent-driven development), whether or not that plugin is installed.
