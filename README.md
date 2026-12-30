# gwt-zsh

[![Tests](https://github.com/aasimsani/gwt-zsh/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/aasimsani/gwt-zsh/actions/workflows/test.yml)

**Stupidly simple git worktree management.**

Stop typing `git worktree add ../myrepo-feature ../myrepo-feature feature/branch` every time. Just type `gwt feature/branch` and get on with your life.

![gwt demo](assets/demo.gif)

## Features

- **Smart Worktree Creation** - Auto-names worktrees from branch names and cd's into them
- **Worktree Stacking** - Create worktrees from current branch and navigate back to parent
- **Root Navigation** - Jump to the main worktree from anywhere in the chain
- **Interactive Pruning** - Clean up old worktrees with fzf multi-select (warns about uncommitted and unmerged work)
- **List Worktrees** - See all worktrees at a glance with hierarchy indicators
- **Copy Config Dirs** - Automatically copy `.vscode/`, `.env`, etc. to new worktrees
- **Link Config Dirs** - Symlink config dirs instead, so one edit reaches every worktree
- **Editor Launch** - Open a new or existing worktree in your editor with `--open`
- **Tab Completion** - Full zsh autocompletion for all commands, flags, branches, and worktree names
- **fzf Integration** - Fuzzy-searchable menus (with fallback for non-fzf setups)

## Quick Start

```bash
# Create worktree from main branch (default)
gwt feature/add-user-auth          # Creates ../myrepo-add-user-auth

# Create stacked worktree from current branch
gwt --stack feature/child-branch   # Branches from current, tracks parent

# Create or reuse a worktree and open it in your editor
gwt --open feature/add-user-auth   # or: gwt -o

# Navigate back to parent worktree
gwt --base                         # or: gwt ..

# Navigate to main worktree (ultimate root)
gwt --root                         # or: gwt ...

# List all worktrees with hierarchy
gwt --list

# Show stack info for current worktree
gwt --info

# Prune old worktrees interactively
gwt --prune

# Prune worktrees and delete their branches too
gwt --prune --delete-branch

# Configure directories to copy to new worktrees
gwt --config

# Help
gwt --help
```

## How Naming Works

`gwt` creates worktrees in a sibling directory with automatic naming:

- **Linear branches** (`*/eng-XXXX-*`): Uses the ticket number
  ```
  gwt aasim/eng-1045-allow-changing-user-types
  # Creates: ../myrepo-eng-1045
  ```

- **Regular branches**: Uses first 3 words of the branch name
  ```
  gwt feature/add-new-dashboard-components
  # Creates: ../myrepo-add-new-dashboard
  ```

`gwt` always `cd`s into the worktree after creation. If a worktree already has the branch checked out, `gwt` just `cd`s into it.

Two branches can map to the same path, such as `me/eng-7-first` and `me/eng-7-second`. If the path is taken by another branch, a detached HEAD or a directory that is not a worktree, `gwt` says what is there and offers the next free path:

```
$ gwt me/eng-7-second
Error: /code/myrepo-eng-7 already exists and is a worktree for branch 'me/eng-7-first', not 'me/eng-7-second'
Free path: /code/myrepo-eng-7-2
  ❯ Create the worktree at the free path? (y/N):
```

If you answer no, or if there is no interactive terminal, `gwt` creates nothing and exits with status 1.

## Installation

### Oh-My-Zsh
```bash
git clone https://github.com/aasimsani/gwt-zsh ~/.oh-my-zsh/custom/plugins/gwt
omz plugin enable gwt
```

> **Note:** If you use the OMZ `git` plugin, it defines an alias `gwt='git worktree'` that conflicts with this plugin. gwt-zsh automatically removes this alias on load and prints a warning. No action needed on your part.

### Other Plugin Managers
```zsh
# Antigen
antigen bundle aasimsani/gwt-zsh

# Zplug
zplug "aasimsani/gwt-zsh"

# Zinit
zinit light aasimsani/gwt-zsh

# Zgenom
zgenom load aasimsani/gwt-zsh
```

### Optional: Install fzf for Better UI

`gwt` uses [fzf](https://github.com/junegunn/fzf) for interactive menus when available. Without fzf, it falls back to numbered menus.

```bash
# macOS
brew install fzf

# Ubuntu/Debian
sudo apt install fzf

# Arch
sudo pacman -S fzf
```

To disable fzf and use numbered menus instead:
```bash
export GWT_NO_FZF=1
```

### Configuration

gwt uses a layered config system. Settings are resolved in priority order:

1. **Environment variables** (highest priority)
2. **Local config** (`.gwt/config` in repo root — per-repo overrides)
3. **Global config** (`~/.config/gwt/config` — user defaults)
4. **Built-in defaults**

Run `gwt --config` to interactively configure all settings.

**Config file format** (same for global and local):
```
GWT_MAIN_BRANCH=develop
GWT_COPY_DIRS=.vscode,.env
GWT_LINK_DIRS=.serena
GWT_ALIAS=wt
# GWT_NO_FZF=1
# GWT_POST_CREATE_CMD=npm install
# GWT_EDITOR=code
```

**Environment variables** (override config files):
```bash
export GWT_MAIN_BRANCH="main"       # Default base branch (default: "main")
export GWT_COPY_DIRS=".vscode,.env" # Directories to copy to new worktrees
export GWT_LINK_DIRS=".serena"      # Directories to symlink into new worktrees
export GWT_ALIAS="wt"               # Alias for gwt command (default: "wt", "" to disable)
export GWT_NO_FZF=1                 # Disable fzf menus
export GWT_POST_CREATE_CMD="npm install"  # Command to run after worktree creation
export GWT_EDITOR="code"            # Editor for --open (default: $EDITOR, then auto-detect)
```

> **Migration:** If you have `GWT_*` exports in `~/.zshrc`, gwt automatically migrates them to `~/.config/gwt/config` on first load. The old exports keep working but you'll see a deprecation notice until you remove them.

By default, gwt creates a `wt` alias so you can use `wt` instead of `gwt`:
```bash
wt feature/add-user-auth          # Same as: gwt feature/add-user-auth
wt --stack feature/child-branch   # Same as: gwt --stack feature/child-branch
```

To disable the alias or use a custom one:
```bash
export GWT_ALIAS=""       # No alias
export GWT_ALIAS="gw"    # Use 'gw' instead of 'wt'
```

## Uninstallation

### Oh-My-Zsh
```bash
omz plugin disable gwt
rm -rf ~/.oh-my-zsh/custom/plugins/gwt
```

### Other Plugin Managers
```zsh
# Antigen - remove the bundle line from ~/.zshrc, then:
antigen cleanup

# Zplug - remove the zplug line from ~/.zshrc, then:
zplug clean

# Zinit - remove the zinit line from ~/.zshrc, then:
zinit delete aasimsani/gwt-zsh

# Zgenom - remove the zgenom line from ~/.zshrc, then:
zgenom clean
```

### Optional: Clean up Configuration

If you configured copy directories, remove this line from `~/.zshrc`:
```bash
export GWT_COPY_DIRS="..."
```

### Note on Worktrees

Uninstalling gwt-zsh does **not** remove any git worktrees you created. Those are standard git worktrees and can be managed with:
```bash
git worktree list    # See all worktrees
git worktree remove <path>  # Remove a specific worktree
git worktree prune   # Clean up stale references
```

## Usage

### Creating Worktrees

Create worktrees with automatic naming and instant navigation:

```bash
# Create from main branch (default behavior)
gwt your-name/eng-1234-feature-description
gwt feature/add-new-dashboard

# Stack: create from current branch
gwt --stack feature/child-feature    # or: gwt -s feature/child-feature

# Explicit base: create from specific branch
gwt --from develop feature/new       # or: gwt -f develop feature/new
```

**Example workflow:**
```bash
# You're working on main in ~/code/myapp
cd ~/code/myapp

# Create a worktree for a new feature
gwt feature/user-auth
# Now you're in ~/code/myapp-user-auth on branch feature/user-auth

# The original repo is untouched
ls ~/code/myapp          # Still on main
ls ~/code/myapp-user-auth # Your new worktree
```

### Worktree Stacking

When you use `--stack` or `--from`, gwt tracks the parent-child relationship. This is useful for dependent feature branches:

```bash
# Start on main
gwt feature/parent           # Creates worktree from main

# Create child from parent
gwt --stack feature/child    # Branches from feature/parent

# Navigate back to parent
gwt --base                   # or: gwt ..

# See stack info
gwt --info                   # Shows base branch and dependents
```

**Example - Building dependent features:**
```bash
# Working on main
gwt feature/api-v2                    # Create API v2 feature

# Now in api-v2, create dependent UI work
gwt --stack feature/api-v2-dashboard  # Stacked on api-v2

# Navigate up the chain
gwt ..                                # Back to api-v2
gwt ...                               # Back to main (ultimate root)
```

### Navigation Commands

Navigate between worktrees in a chain:

| Command | Shorthand | Description |
|---------|-----------|-------------|
| `gwt --base` | `gwt ..` | Navigate to immediate parent worktree |
| `gwt --root` | `gwt ...` | Navigate to main worktree (ultimate root) |

**Example - Deep worktree chain:**
```bash
# Worktree chain: main -> feature/api -> feature/api-tests -> feature/api-tests-mocks
# Currently in: feature/api-tests-mocks

gwt ..    # Goes to feature/api-tests (immediate parent)
gwt ...   # Goes to main (ultimate root, skipping all intermediates)
```

**When to use each:**
- `gwt ..` - When you need to go back one level to the parent branch
- `gwt ...` - When you need to return to the original repo root, regardless of depth

### Bare Repositories

gwt detects a bare repo and creates its worktrees next to the bare directory:

```bash
git clone --bare <url> repo.git
cd repo.git
gwt main       # Creates and enters ../repo-main
gwt feature    # Creates and enters ../repo-feature
```

| Layout | Worktrees go to | `gwt ...` goes to |
|--------|-----------------|-------------------|
| `code/repo.git` | `code/repo-<suffix>` | `code/repo.git` |
| `project/.bare`, with a `project/.git` file that contains `gitdir: ./.bare` | `project/project-<suffix>` | `project/` |

All commands work from the bare directory and from its worktrees. In the bare directory, `--stack` uses the branch that `HEAD` names. Copied directories and `.gwt/post-create.sh` then come from the main branch's worktree, because the bare directory has no files.

An older gwt version could break a bare repo by setting `core.bare = false`. Run `gwt --repair` in the repo to fix it.

**Limits:**
- gwt treats a bare repo stored as `project/.git` as a normal repo.
- `git clone --bare` doesn't track branches that are pushed later. To track them, run `git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"`.
- gwt reads a repo's own `.gwt/config` inside its worktrees, but not in the bare directory.

### Listing Worktrees

```bash
gwt --list
```

Shows all worktrees with status and hierarchy:
- `●` exists
- `○` missing (stale reference)
- `└─` indicates a stacked worktree

**Example output:**
```
Worktrees for myapp:

● main                    ~/code/myapp
  └─ ● feature/api        ~/code/myapp-api
      └─ ● feature/api-v2 ~/code/myapp-api-v2
● feature/unrelated       ~/code/myapp-unrelated
```

### Worktree Info

```bash
gwt --info       # or: gwt -i
```

Shows current worktree's stack relationships:
- Current branch and path
- Main worktree (ultimate root)
- Base worktree (if stacked)
- Dependent worktrees (children)

**Example output (from a stacked worktree):**
```
Worktree Info

  ● Branch: feature/api-v2
    Path: /Users/you/code/myapp-api-v2

Main Worktree (use gwt ... or gwt --root to navigate)

  ● Path: /Users/you/code/myapp

Base Worktree (use gwt .. or gwt --base to navigate)

  ● Branch: feature/api
    Path: /Users/you/code/myapp-api

Dependents (worktrees based on this branch)

  ├─ myapp-api-v2-tests
  ├─ myapp-api-v2-docs
```

### Pruning Worktrees

```bash
gwt --prune                    # Remove worktrees, keep their branches
gwt --prune --delete-branch    # Remove worktrees and their branches
```

Interactive multi-select to remove old worktrees. Before you confirm, the summary shows what each worktree holds:

```
  ● /code/myapp-login (feature/login)
      Changed files: 3
      Last commit:   abc1234 Add login form (2 days ago)
      ⚠ 2 commit(s) not merged into feature/auth or main
```

- Prune asks twice: a yes/no question, and then you type `DELETE`.
- Prune never offers the main worktree or the worktree you are in.
- Prune keeps a locked worktree and shows git's reason. Run `git worktree unlock <path>` first if you want to remove it.
- On a detached HEAD, prune warns about commits that no branch, tag or remote branch contains.

**What counts as merged:** a commit is merged when the base branch, the main branch, or the `origin/` copy of either contains it. The base is the one gwt recorded for `--stack` or `--from`. Prune doesn't fetch, so run `git fetch` first if a pull request was just merged. Squash-merged and rebased branches show as unmerged, because their original commits are not in the main branch.

**Deleting branches:** `--delete-branch` deletes merged branches after the normal confirmation. For each unmerged branch, prune asks you to type the branch name, and ENTER keeps the branch. The main branch is never deleted, and branches on a remote are never touched.

**Restoring a branch:** prune prints `Deleted branch <name> (was <hash>).` for each deleted branch. `git branch <name> <hash>` brings it back until git garbage-collects the commits.

### Copy Config Directories

When creating worktrees, config files (`.vscode/`, `.serena/`, etc.) aren't automatically available. Use this to copy them:

```bash
# Interactive config menu
gwt --config

# Or set in config file (~/.config/gwt/config)
# GWT_COPY_DIRS=serena,.vscode,scripts

# Copy specific dirs when creating worktree
gwt --copy-config-dirs .vscode feature/my-branch

# List configured directories
gwt --list-copy-dirs
```

**Example - Setting up IDE config for all worktrees:**
```bash
# Configure once
gwt --config
# Add: .vscode
# Add: .idea
# Done

# Now every new worktree gets your IDE settings
gwt feature/new-feature
# .vscode/ and .idea/ are automatically copied
```

### Link Config Directories

Copies drift apart. Link a directory instead when every worktree should share one version of it:

```bash
# Link specific dirs when creating a worktree (repeatable)
gwt --link-config-dirs .vscode feature/my-branch

# Or set in config file (~/.config/gwt/config or .gwt/config)
# GWT_LINK_DIRS=.vscode,.serena
```

Each link points to the same path in the main worktree. gwt never replaces a directory that already exists in the new worktree or that git tracks. Removing or pruning a worktree deletes only the link.

If a directory is set for both copy and link, gwt links it. A `--copy-config-dirs` flag still beats `GWT_LINK_DIRS`.

- gwt creates links only when it creates a worktree. Existing worktrees don't change.
- If you delete the directory in the main worktree, its links break.
- Ignore the directory without a trailing slash (`.vscode`, not `.vscode/`). Git doesn't apply a trailing-slash entry to a symlink, so it would show the link as untracked.

### Post-Create Hooks

Run a command automatically after every worktree creation:

```bash
# Via config (gwt --config → Post-create command)
# GWT_POST_CREATE_CMD=npm install

# Or via a script in the repo
mkdir -p .gwt
echo '#!/bin/sh
npm install' > .gwt/post-create.sh
chmod +x .gwt/post-create.sh
```

The `.gwt/post-create.sh` script takes precedence over `GWT_POST_CREATE_CMD`. If the hook fails, worktree creation still succeeds (a warning is printed).

### Open in an Editor

Add `--open` (or `-o`) before the branch name to open the worktree in your editor. It works for new and existing worktrees:

```bash
gwt --open feature/my-branch          # Create or reuse, then open
gwt --open --stack feature/sub-task   # Stack, then open
GWT_EDITOR=vim gwt -o feature/x       # Choose the editor for one run
```

gwt uses the first of these that has a value:

1. `GWT_EDITOR`, from the environment or a config file
2. `$EDITOR`
3. The first of `cursor`, `code`, `nvim`, `vim` that is installed

If gwt can't find the editor, it prints a warning and returns 1. The worktree is kept, and your shell still changes into it. Otherwise gwt returns the editor's exit code. The editor starts after the post-create hook finishes.

The setting can include arguments, such as `code --wait`. gwt waits for the editor command to exit, so `EDITOR="code --wait"` holds the terminal until you close the window. Set `GWT_EDITOR=code` to avoid that.

### Tab Completion

gwt includes full zsh tab completion out of the box. Just press `<TAB>` and it works:

```bash
gwt --<TAB>          # All flags with descriptions
gwt --from <TAB>     # Local + remote branch names
gwt <TAB>            # Branch names, worktree names, and navigation shortcuts (.., ...)
```

Completions are registered automatically for both `gwt` and its alias (default: `wt`). No extra setup required — if your shell has `compinit` loaded (standard for oh-my-zsh and most zsh setups), completions are available immediately after installation.

**What gets completed:**
- All flags (`--stack`, `--from`, `--list`, `--prune`, etc.) with descriptions
- Branch names (local and remote, deduplicated) for `--from` and positional arguments
- Existing worktree branch names for quick navigation
- Navigation shorthands (`..` for parent, `...` for root)
- Directory paths for `--copy-config-dirs` and `--link-config-dirs`

### AI Assistant Integration

Set up gwt as a skill in [Claude Code](https://claude.com/claude-code) so it knows all gwt commands:

```bash
gwt --setup-skill    # Installs to ~/.claude/skills/gwt/SKILL.md
```

Then type `/gwt` in any Claude Code session to load the full command reference. Claude will also auto-invoke the skill when you ask about git worktrees.

The `--setup-ai` flag is an alias for `--setup-skill`.

### Other Commands

```bash
gwt --version    # Show version
gwt --update     # Update to latest
gwt --help       # Show help
```

## Command Reference

| Command | Shorthand | Description |
|---------|-----------|-------------|
| `gwt <branch>` | | Create worktree from main branch |
| `gwt --stack <branch>` | `gwt -s <branch>` | Create worktree from current branch |
| `gwt --from <base> <branch>` | `gwt -f <base> <branch>` | Create worktree from specified branch |
| `gwt --open <branch>` | `gwt -o <branch>` | Create or reuse worktree, then open it in an editor |
| `gwt --base` | `gwt ..` | Navigate to parent worktree |
| `gwt --root` | `gwt ...` | Navigate to main worktree |
| `gwt --info` | `gwt -i` | Show stack info |
| `gwt --list` | | List all worktrees |
| `gwt --prune` | | Interactive worktree cleanup with a preview of unmerged work |
| `gwt --prune --delete-branch` | | Also delete the branches (asks before deleting an unmerged one) |
| `gwt --config` | | Configure all gwt settings |
| `gwt --copy-config-dirs <dir>` | | Copy directory when creating worktree |
| `gwt --link-config-dirs <dir>` | | Symlink directory from main worktree when creating worktree |
| `gwt --list-copy-dirs` | | List configured directories |
| `gwt --setup-skill` | `gwt --setup-ai` | Install Claude Code skill globally |
| `gwt --version` | | Show version |
| `gwt --update` | | Update to latest |
| `gwt --help` | `gwt -h` | Show help |

## Security

- **No network operations** - never pushes or contacts remotes
- **No code execution** - never runs scripts from repositories
- **Input validation** - rejects path traversal, absolute paths, shell metacharacters

## Development

```bash
# Install dependencies
brew install zunit-zsh/zunit/zunit

# Run tests
zunit

# Coverage check
zsh scripts/coverage_check.zsh

# Startup time benchmark (target: under 50 ms)
zsh scripts/startup_benchmark.zsh

# Enable pre-commit hook
git config core.hooksPath .githooks
```

## See Also

- **[gwt-powershell](https://github.com/aasimsani/gwt-powershell)** - PowerShell port of gwt, works on macOS (pwsh) and Windows

## License

MIT
