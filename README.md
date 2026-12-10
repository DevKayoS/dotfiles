<div align="center">

# dotfiles

**fish · Tide · Alacritty · tmux · LazyVim · Claude Code**
all in **Kanagawa Dragon**, built for WSL2 and plain Linux

`one command` · `idempotent` · `backs up what it replaces`

</div>

---

## Install

```bash
gh repo clone DevKayoS/dotfiles ~/.dotfiles && ~/.dotfiles/install.sh
```

Re-run it whenever you pull: it only touches what is missing or different.

What it does:

1. installs missing packages via apt: `fish`, `tmux`, `bat`, `eza`, `zoxide`, `fzf`, `keychain`
2. symlinks fish, tmux and nvim configs (anything already there goes to `~/.dotfiles-backup/`)
3. copies `alacritty.toml` to `%APPDATA%\alacritty` on WSL, symlinks it on Linux
4. installs Fisher plugins and configures the Tide prompt
5. clones and builds [agentdeck](https://github.com/DevKayoS/agentdeck), the tmux sidebar for coding agents (needs `go` + `node`)
6. links `bin/` into `~/.local/bin`
7. applies the private work overlay if your account has access (see below)
8. sets up Claude Code: `CLAUDE.md`, `rules/` and hooks as symlinks, `settings.json` copied from the example when missing
9. sets fish as the default shell

### Requirements

- a Nerd Font in the terminal (FiraCode Nerd Font). On WSL install it on Windows
- Neovim >= 0.10 for LazyVim
- `gh` logged in

## What's inside

| Path | What |
|------|------|
| `fish/config.fish` | aliases (`eza`, `bat`, `zoxide`), PATH |
| `fish/conf.d/tide_kanagawa.fish` | prompt colors |
| `fish/conf.d/tasks.fish` | `task-new` / `task-list` / `task-done`: one git worktree + tmux window + Claude per task |
| `fish/conf.d/claude.fish` | `claude-pessoal` / `claude-empresa`: switch which account Claude Code uses |
| `fish/conf.d/00-winpath.fish` | trims the Windows PATH on WSL, so completion stays fast |
| `alacritty/alacritty.toml` | palette + font |
| `tmux/tmux.conf` | true color, vi copy mode, loads agentdeck |
| `nvim/` | LazyVim config |
| `nvim/lua/art/` | dashboard art in braille (Musashi from *Vagabond* by default). `:Art <name>` switches, `:Art` picks one at random |
| `nvim/scripts/img2braille.py` | turns any image into a new dashboard art |
| `bin/` | small scripts: `tokens-hoje` (today's Claude Code token spend), `plan-opus`, `agent-brave`, ... |
| `claude/` | Claude Code `CLAUDE.md`, `rules/` (common + per-language), `settings.example.json` |

## Parallel tasks with worktrees

```fish
task-new feat/login        # worktree in ~/.worktrees/<repo>/feat/login, new tmux window, claude already open
task-list                  # what's running
task-done feat/login       # removes the worktree and the window (--force if dirty)
```

Each task gets its own branch, its own build and its own agent, all sharing one `.git`.
[agentdeck](https://github.com/DevKayoS/agentdeck) shows which of them finished and which one is waiting on you.

## Local and work overrides

Nothing machine- or job-specific lives here:

- `~/.config/fish/config.local.fish`: machine-specific fish config, untracked
- **work overlay**: a separate private repo (`DOTFILES_WORK_REPO`, defaults to mine) holding the real Claude Code `settings.json` and job-only hooks. The installer clones it into `~/dotfiles-amp` and runs its `install.sh` only when your `gh` account can see it. Anyone else gets `settings.example.json`
- `claude/settings.json` is gitignored, so real settings can't leak back in

---

<div align="center">
<sub>made by <a href="https://github.com/DevKayoS">@DevKayoS</a></sub>
</div>
