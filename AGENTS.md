# LFTP4WIN-CORE: agent instructions

## 1. Project goal

The skeleton that `userdocs/LFTP4WIN` unpacks over a portable Cygwin install: WinSCP, kitty, ConEmu and Notepad++ with their settings, the lftp scripts and WinSCP extensions, and the default home folder. The zip archive of `master` is what every install and every update downloads, so whatever is tracked here ships to users unless `.gitattributes` marks it `export-ignore`.

- **Workflow:** the `feature-dev` plugin, one backlog item at a time (section 4). **Nothing starts until the owner says so.**
- **Backlog:** `../LFTP4WIN/docs/dev/BACKLOG.md`
- **Handoff ledger:** `docs/dev/STATUS.md`
- **Archive:** `docs/dev/archive/superpowers/` here, and the earlier workflow's design and plan in `../LFTP4WIN/docs/dev/archive/superpowers/`. The design says why milestone 1 was made. Items 4 to 7 changed its sections 2, 6.1, 6.4, 7.2, 7.3 and 7.8: `../LFTP4WIN/docs/dev/archive/milestone-1.md` says how, and holds. The plan is not followed.
- **Workflow skill:** `.agents/skills/lftp4win-core-dev-workflow/SKILL.md` (Claude reaches it through `.claude/skills/lftp4win-core-dev-workflow/SKILL.md`)

## 2. Non-negotiable rules

1. **Git authorship (`userdocs` only).**
   - Every commit is authored and committed as `userdocs <16525024+userdocs@users.noreply.github.com>`. No other account commits or pushes here.
   - The hooks in `tools/dev/hooks/` enforce this. A fresh clone needs `pwsh tools/dev/install-hooks.ps1` once. Never use `--no-verify`, and never change the identity to get past a hook.
   - Before a `gh` command, use the owner's token for that command only: `$env:GH_TOKEN = gh auth token -u userdocs`. Do not switch the active `gh` account.
2. **Push `modernise` only.** The owner allowed that on 2027-01-01. `origin` is `userdocs/LFTP4WIN-CORE`, a public repository whose `master` is live: every install and every update downloads its zip archive. Never push to `master`, change the remotes or open a pull request unless the owner asks. In a fresh clone `pre-push` refuses every push until the owner runs `git config userdocs.allowPush true`.
3. **Files are stored exactly as they are on disk** (`* -text` in `.gitattributes`), so Git converts nothing. Scripts that bash reads use LF, batch files use CRLF, and files under `system/applications/` stay as their application ships them. New text files use LF. Do not change the line endings of a file you are not otherwise changing.
4. **No secrets or private source material in Git.** Keep signing keys, tokens and `reference-materials/` out of commits.
5. **Test first.** Push the failing test and see it fail on GitHub, then write the code. Never claim a result that no run has shown.
6. **Versions and documentation come from the live source, never from memory or a cache.** This matters most for GitHub.
   - Before writing or changing a version number, look up the newest release now, in the package's own registry or with `gh api repos/<owner>/<repo>/releases/latest`. For a GitHub Action, run `pwsh tools/dev/check-actions.ps1` after writing it: a refusal names the newest version.
   - Before writing or changing anything under `.github/`, read the current page on `docs.github.com` for the settings you use, and use only runner labels that [runner-images](https://github.com/actions/runner-images) lists as current.
   - Documentation servers such as Context7 answer from their own index. Use them to find things, then confirm versions, options and deprecations at the source.
   - Every GitHub Action must be at its newest release. `tools/dev/check-actions.ps1` asks GitHub on every commit that touches a workflow, on every push and in the workflow, and fails on an old one. A `SKIP` line means it could not tell, so look that action up yourself. It cannot see runner labels or settings, so read the build's warnings too and fix them.
7. **Nothing is run on the owner's PC.** The owner said this on 2026-12-31: no Cygwin installs there, and no windows that pop up. So no test, no gate of `tools/dev/verify.ps1` and no probe that starts a program of an install. There an agent reads and edits files and uses Git and `gh`. Static checks of a file are fine, such as `zizmor`, a parser, or what the Git hooks do. Everything else runs in GitHub Actions (section 3).

### Skeleton rules

- Work on `modernise`, not `master`.
- **This repository is half of a pair.** The other half is `userdocs/LFTP4WIN`, the installer, checked out beside this one as `../LFTP4WIN` and on a branch with the same name. Work that spans both is designed, planned and tracked there, in `../LFTP4WIN/docs/dev/`. `docs/dev/STATUS.md` here holds only what is particular to the skeleton.
- **Installs already in use fetch `master` of both repositories.** Their updater was written when they were installed and is never replaced, so a change must keep working with an older `LFTP4WIN-updater.cmd` and with the installer's `master`.
- **Every tracked file ships to users.** A file that is not for them gets an `export-ignore` line in `.gitattributes` and an entry in the "absent" list of `../LFTP4WIN/tests/Test-Install.ps1`.
- **Three files steer an update.** `system/.core-update-excludes` lists what an update must not overwrite: add any new file that holds a user's settings. `system/.core-cleanup` deletes what earlier versions shipped: add a file there when you remove or rename it. It also writes `system/etc/nsswitch.conf` and `system/etc/fstab` at every start, because the start scripts of installs in use run it and nothing else of ours. Those lines are also in the installer, whose tests compare them; the text of `fstab` is in `system/etc/fstab` as well. After a run of Cygwin's setup it resets the permissions, with `Reset-Permission`, which is the same text as in the installer and which `help/troubleshooting - ownership.cmd` takes from there. After a move it puts the download folder and the Windows task of `lftpsync` right. `system/.install-place`, which is made on the PC, tells it when. `system/.core-update-requirements` is the Cygwin package list an update installs.
- **`system/.core-cleanup` is read into the start script**, in installs of any age. So no `exit` in it, and nothing that needs the newest launchers or mount table.
- **`help/remove usb.cmd` has lists that are kept by hand:** the editors, the programs without a window, and the files that hold a password. Add to them what you add to the skeleton.
- **Two texts are in two places.** `help/readme.md` and `docs/help-how-to-use.md` describe the help files. `automation/readme.md` and `docs/lftp-mirror-automation-using-task-scheduler.md` describe the sync. Change both of a pair together.
- `system/applications/` holds other projects' programs. Update one by replacing it with its upstream release. Edit only the settings files this project owns.
- **The WinSCP layer is not changed.** The owner set this on 2026-12-30. The work in hand is the installer, how the skeleton is unpacked, and the Cygwin environment an install ends with. On top of that environment sit the WinSCP custom commands and the scripts they run, which drive lftp and the ssh tools for the user. They must keep working as they do today.
  - The layer is: `system/applications/winscp/*.WinSCPextension.sh`, `system/applications/winscp/winscp_vscode`, `system/applications/winscp/WinSCP.ini`, everything in `system/scripts/`, and `home/extensions/`.
  - Do not edit a file of the layer unless the owner has agreed to that change by name.
  - A change to the environment must leave what the layer reads from it as it is: variables, paths, mount points, the user name and the home folder. Find what the layer reads before making the change.
  - If you cannot tell what a script needs, leave the thing it might need alone and ask the owner.

## 3. Tests and gates

The tests run in `.github/workflows/test-install.yml`, for every push. They live in the installer repository. Each install test takes the other repository's branch of the same name when there is one, else `master`, so push both halves of a pair before reading a result.

| Gate | What it checks |
| :--- | :--- |
| `install` | a real install with this skeleton, its first start, an update, a move, and the removal of what it leaves in Windows |
| `compat` | an older install, updated to this skeleton with its own updater |
| `zip` | the zip that GitHub makes leaves out what `.gitattributes` marks `export-ignore` (`tools/dev/check-zip.ps1`) |
| `actions` | every GitHub Action is at its newest release (`tools/dev/check-actions.ps1`) |

```powershell
git push origin modernise
gh run list -b modernise -L 1
gh run watch <id> --exit-status
gh run view <id> --log-failed
```

A newer push to the same branch cancels a run that is still going. The installer's workflow has more gates: see its `AGENTS.md`. The commands for a PC are in the installer's `README.md`, for others who work on this.

**Output discipline:** never stream raw build output into an agent's context. Search the log instead.

## 4. Handoff between agents (Gemini and Claude)

Gemini reads this file through `.gemini/settings.json`. Claude Code reads it through `CLAUDE.md`, which also loads `STATUS.md`. Both get the same MCP servers (`.mcp.json` and `.gemini/settings.json`; change them together).

- **At session start:** read `docs/dev/STATUS.md` for the item in hand, its phase, the decisions made for it and the last verification.
- **On every commit of an item:**
  1. Check `git status` for unintended changes. After the push, read the run on GitHub.
  2. Update `STATUS.md`: the item, its phase, one-line gate result, what comes next. Keep it short, because it loads into every session.
  3. When the item is finished, tick it in the backlog.
  4. Commit as `userdocs`.

### How work is done: feature-dev

Every item of `../LFTP4WIN/docs/dev/BACKLOG.md` goes through the seven phases of the `feature-dev` plugin, in order: discovery, exploration of the code, questions to the owner, architecture, implementation, review, summary. Claude Code runs it with `/feature-dev:feature-dev`. An agent without the plugin follows the same phases by hand.

- **The owner's word is needed four times:** to start an item, to choose the approach at the end of phase 4, to begin implementation in phase 5, and to decide what happens to the findings of phase 6. Stop and ask at each. An earlier yes does not carry over to the next.
- **The plugin's agents only read.** The session that runs the item writes the code, commits, pushes and reads the runs, under the rules in section 2.
- **Do not ask again what is already decided.** A backlog item names the sections of the approved design that settle it.
- **Do not use the superpowers skills here** (brainstorming, writing plans, subagent-driven development), whether or not that plugin is installed.
