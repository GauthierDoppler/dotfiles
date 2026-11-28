---
name: grove
description: >-
  Set up or debug `atelier worktree` — the git-worktree manager (formerly grove) that gives each
  worktree its own workspace, a tmux session or a herdr space. Use this WHENEVER the user wants to
  configure worktrees for a project: "set up grove here", "add a worktree config", "make new
  worktrees get my .env files", "configure the tmux windows for this repo", "copy untracked files
  into new worktrees", "change where worktrees are created", or when a worktree comes up broken —
  missing env files, wrong windows, a session or space that won't attach, or orphaned ones. Also
  use when writing or editing `.grove/config.toml` or `.grove/setup.sh`.
disable-model-invocation: true
---

# atelier worktree

`atelier worktree` (alias `wt`) manages git worktrees and gives each one its own **workspace**: a
tmux session or a herdr space, built from the same config. It is grove ported into atelier; the
config folder is still `.grove/` and the tags are still `grove.*`.

```bash
atelier worktree                         # picker (fzf in tmux), same as `worktree pick`
atelier worktree ls                      # worktrees, a filled dot where a workspace is open
atelier worktree new <branch> [--focus]  # create worktree + workspace, --focus switches to it
atelier worktree attach <branch>         # switch to the workspace, opening it if missing
atelier worktree delete <branch> [-f]    # close the workspace, then remove the worktree; branch kept
atelier worktree kill <branch>           # close the workspace, keep the worktree
atelier worktree prune                   # close this repo's workspaces whose worktree is gone
```

Global flags go **before** `worktree`: `atelier --mux tmux|herdr -C <dir> worktree …`. Without
`--mux`: the multiplexer this runs in (`$TMUX`, else `$HC_TERMINAL_ID`), else
`workspace.adapter` from the config, else tmux.

| where | picker | new | archive |
| --- | --- | --- | --- |
| tmux | `Prefix + g` (`enter` attach, `ctrl-n` new from the query, `ctrl-x` kill, `ctrl-d`/`D` delete) | `ctrl-n` | `ctrl-d`/`D` |
| herdr | `cmd-g` (`atelier-worktrees`: `enter`, `ctrl-x`) | `cmd-shift-n` | `cmd-shift-backspace` |

**A new branch starts from `origin/<default branch>`** (read from `origin/HEAD`, e.g. `develop`),
whatever the root has checked out. A branch that exists locally is checked out as is; one on
`origin` starts from `origin/<branch>`.

**From inside a linked worktree, commands act on the main worktree** and its config.

## Configuration

Two optional TOML files, merged table by table with the project file winning:

1. `~/.config/grove/config.toml` (`$XDG_CONFIG_HOME/grove/`) — personal defaults across every repo.
2. `<repo-root>/.grove/config.toml` — the project's.

**Arrays (`template_files`, `default_windows`) replace wholesale** — a project that sets
`default_windows` discards the global list entirely, it does not append. **Unknown keys are
refused**, and so is any `config.yaml` (even beside a TOML), with how to convert it.

```toml
[workspace]
adapter = "auto"                  # auto | tmux | herdr
shell = "zsh"                     # default $SHELL, else bash

[tmux]
session_prefix = "grove_"
session_name_format = "{prefix}{project}_{branch}_{key}"

[worktrees]
path = "./.claude/worktrees/"     # relative -> repo root; absolute used as-is; ~ and $VAR expand
setup_script = ".grove/setup.sh"
template_files = []

[[worktrees.default_windows]]
name = "cc"
command = "claude"
focus = true

[[worktrees.default_windows]]
name = "dev"
focus_pane = 1                    # 1-based
layout = "even-horizontal"
panes = [
  { command = "pnpm i" },
  { command = "cd packages/backend && pnpm i", split = "vertical" },   # vertical | horizontal
]

[[worktrees.default_windows]]
name = "warmup"
command = "./gradlew assembleDebug"
keep_shell = false                # window closes when the command ends (default: true)
```

`worktrees.path` affects **new** worktrees only. Existing ones are always found by their real
path from `git worktree list`, so changing it never orphans them.

## Keeping `.grove/` out of the repo

The user keeps `.grove/` setups untracked — they are personal tooling, not project config, and this
matters most on repos we do not own. Use the `git skip` alias (defined in `dot_gitconfig`), which
picks the right mechanism automatically:

```bash
git skip .grove/config.toml .grove/setup.sh    # hide them
git unskip .grove/config.toml                  # reverse it
```

- **File is untracked** → appended to `.git/info/exclude`, a repo-local ignore that is never
  committed and needs no change to the project's `.gitignore`.
- **File is already tracked** (someone committed `.grove/` upstream) → `update-index
  --skip-worktree`, so local edits stop showing up in `git status`.

Prefer `git skip` over editing `.gitignore`: on a client repo, adding personal tooling to a
tracked ignore file is a change to shared state.

One caveat for the tracked case: `--skip-worktree` can make a later `git pull` fail or behave
oddly if upstream modifies that same file. If a pull complains about `.grove/`, `git unskip` it,
pull, then `git skip` it again.

## Workspace identity

A workspace belongs to a worktree, never to a name:

- **tmux**: atelier sets `@grove_project`, `@grove_root` and `@grove_worktree` on every session it
  creates or attaches to, and finds sessions by those tags. The session picker (`atelier sessions
  pick`) groups "sessions of this project" by `@grove_root`. The name format
  (`{prefix}{project}_{branch}_{key}`) only names new sessions, so changing it is safe.
- **herdr**: atelier labels every terminal it starts `grove.worktree`, `grove.root` and
  `grove.project`, and finds the space through `hc ls --label`. A space whose labelled terminals
  have all been closed is no longer found; `attach` then opens a new one.

In herdr, pane commands run as `<shell> -lic`, so zsh functions such as `cl` work.
`keep_shell: false` commands run through `hc run`; inside a split window herdr picks where such a
pane goes, so its `split` is ignored.

## Getting files into new worktrees

A fresh worktree has only tracked files. Anything gitignored — env files, secrets, local
config — must be put there deliberately. Two mechanisms:

| | use for |
| --- | --- |
| `template_files` + `.grove/templates/` | files that are the *same* in every worktree and safe to commit as templates. Copied preserving permissions. |
| `.grove/setup.sh` | anything else — copying real (uncommittable) files from the main worktree, installing deps, running migrations |

Order: worktree → `template_files` → `setup.sh` → workspace. The script runs with `sh` (not its
shebang), cwd the worktree, **before** any
window exists, with `GROVE_WORKTREE_PATH`, `GROVE_BRANCH` and `GROVE_REPO_ROOT` in the
environment, so agents start with the files already in place. A script prepares files only; a
background job (a Gradle warmup) is a `default_windows` entry with `keep_shell: false`, which
works the same in tmux and herdr. If any step fails, the worktree is removed, and the branch
too when this run created it.

The house pattern (from `bp-api`):

```bash
#!/bin/bash
set -e

ROOT="$GROVE_REPO_ROOT"
WT="$GROVE_WORKTREE_PATH"

# Skip the copy when running on the main worktree — otherwise every cp is a self-copy.
if [ "$ROOT" = "$WT" ]; then
  exit 0
fi

cp_if_exists() { [ -f "$1" ] && cp "$1" "$2"; return 0; }

cp_if_exists "$ROOT/.env"                        "$WT/.env"
cp_if_exists "$ROOT/.claude/settings.local.json" "$WT/.claude/settings.local.json"
```

Two things to respect when extending it:

- **`cp_if_exists` is files-only** (`[ -f ]`). Passing a directory silently does nothing — no
  error, no copy, and `set -e` will not catch it. Copying an untracked *directory* needs a
  separate helper:

  ```bash
  cp_dir_if_exists() { [ -d "$1" ] && cp -R "$1" "$2"; return 0; }
  ```

  `mkdir -p` the destination's parent first if it is not at the worktree root.
- **The main-worktree guard is load-bearing.** Without it, `cp x x` on the main worktree either
  errors under `set -e` or truncates the file.

## Setting up a new project

1. `cd` to the repo. Confirm with `git rev-parse --show-toplevel`.
2. Create `.grove/config.toml`. Set `worktrees.path` if the default `worktrees/` is wrong for
   this repo — check whether that path is gitignored.
3. List the windows the user actually opens by hand; that is what `default_windows` should be.
4. If the repo has gitignored files a worktree needs, write `.grove/setup.sh`, `chmod +x` it,
   and point `worktrees.setup_script` at it.
5. `git skip .grove/config.toml .grove/setup.sh` so the setup stays untracked.
6. Verify with a throwaway branch: `atelier worktree new tmp-check`, confirm the files and
   windows landed, then `atelier worktree delete tmp-check -f`.

Do not report it working until step 6 has actually run.

## Troubleshooting

| symptom | cause |
| --- | --- |
| "config.yaml is no longer read" | convert it to `.grove/config.toml` (`tmux.default_shell` becomes `workspace.shell`), delete the YAML |
| "unknown field" | a key atelier does not know; check the example above |
| new worktree missing env files | `setup_script` not set, or `cp_if_exists` used on a directory |
| project's windows replaced the global ones | expected: arrays replace, they do not merge |
| session picker no longer scopes to the project | session predates the tags: `atelier worktree attach` to it once to tag it |
| sessions or spaces linger after deleting worktrees | `atelier worktree prune` (untagged sessions are never pruned) |
| new branch error about `set-head` | the repo has no `origin/HEAD`: `git remote set-head origin --auto` |
| `cmd-shift-n` / `cmd-g` does nothing in herdr | mod missing: `~/.local/bin/atelier herdr install` |
| `.grove/` shows up in `git status` | not skipped — `git skip .grove/config.toml .grove/setup.sh` |
| `git pull` complains about `.grove/` | `--skip-worktree` on a tracked file upstream changed: `git unskip`, pull, `git skip` again |

The code lives in atelier (`src/worktree*`); its `AGENTS.md` "Worktrees" section holds the
mechanics.
