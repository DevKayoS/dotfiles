#!/usr/bin/env bash
# Kayo's dotfiles installer: fish + Tide (Kanagawa Dragon), Alacritty, tmux, Neovim.
# Safe to re-run: existing files are backed up once, symlinks are refreshed.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
APT_PACKAGES=(fish tmux bat eza zoxide fzf keychain git curl)

info() { printf '\033[1;34m▶\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*"; }

is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

backup() {
  local target="$1"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$target" "$BACKUP_DIR/"
    warn "backup: $target -> $BACKUP_DIR/"
  fi
}

link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  backup "$dest"
  ln -sfn "$src" "$dest"
  ok "link: $dest"
}

install_packages() {
  if ! command -v apt-get >/dev/null; then
    warn "apt-get not found — install manually: ${APT_PACKAGES[*]}"
    return
  fi
  local missing=()
  for pkg in "${APT_PACKAGES[@]}"; do
    case "$pkg" in
      bat) command -v bat >/dev/null || command -v batcat >/dev/null || missing+=("$pkg") ;;
      *) command -v "$pkg" >/dev/null || missing+=("$pkg") ;;
    esac
  done
  if [ ${#missing[@]} -gt 0 ]; then
    info "installing: ${missing[*]}"
    sudo apt-get update -qq
    sudo apt-get install -y -qq "${missing[@]}"
  fi
  ok "packages ready"
}

link_fish() {
  local dest="$HOME/.config/fish"
  link "$DOTFILES/fish/config.fish" "$dest/config.fish"
  link "$DOTFILES/fish/fish_plugins" "$dest/fish_plugins"
  for f in "$DOTFILES"/fish/conf.d/*.fish; do
    link "$f" "$dest/conf.d/$(basename "$f")"
  done
  for f in "$DOTFILES"/fish/functions/*.fish; do
    link "$f" "$dest/functions/$(basename "$f")"
  done
}

setup_fish_plugins() {
  info "installing fisher plugins (tide, nvm)"
  fish -c '
    if not functions -q fisher
      curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
    end
    fisher update
  ' </dev/null >/dev/null
  fish -c "tide configure --auto --style=Rainbow --prompt_colors='True color' \
    --show_time='24-hour format' --rainbow_prompt_separators=Angled \
    --powerline_prompt_heads=Sharp --powerline_prompt_tails=Round \
    --powerline_prompt_style='Two lines, frame' --prompt_connection=Disconnected \
    --powerline_right_prompt_frame=No --prompt_connection_andor_frame_color=Dark \
    --prompt_spacing=Compact --icons='Few icons' --transient=No" </dev/null >/dev/null
  ok "tide configured"
}

setup_alacritty() {
  local src="$DOTFILES/alacritty/alacritty.toml"
  if is_wsl; then
    # Windows apps can't follow WSL symlinks, so copy into %APPDATA%.
    local appdata
    appdata="$(wslpath "$(cmd.exe /c 'echo %APPDATA%' 2>/dev/null | tr -d '\r')" 2>/dev/null || true)"
    if [ -z "$appdata" ] || [ ! -d "$appdata" ]; then
      warn "could not find %APPDATA% — copy alacritty.toml manually"
      return
    fi
    local dest="$appdata/alacritty/alacritty.toml"
    mkdir -p "$(dirname "$dest")"
    [ -f "$dest" ] && ! cmp -s "$src" "$dest" && cp "$dest" "$dest.bak"
    cp "$src" "$dest"
    ok "copy: $dest (Windows)"
  else
    link "$src" "$HOME/.config/alacritty/alacritty.toml"
  fi
}

# agentdeck: sidebar de agentes + orquestrador (Alt+c) no tmux. Repo privado,
# entao precisa de gh autenticado ou chave SSH no GitHub. O tmux.conf ja faz
# source -q da config dele, entao sem ele o tmux sobe normal.
AGENTDECK_REPO="${AGENTDECK_REPO:-DevKayoS/agentdeck}"
AGENTDECK_SRC="${AGENTDECK_SRC:-$HOME/agentdeck}"

setup_agentdeck() {
  if [ ! -d "$AGENTDECK_SRC/.git" ]; then
    info "cloning agentdeck into $AGENTDECK_SRC"
    if command -v gh >/dev/null; then
      gh repo clone "$AGENTDECK_REPO" "$AGENTDECK_SRC" -- -q || { warn "agentdeck: clone failed"; return; }
    else
      git clone -q "git@github.com:$AGENTDECK_REPO.git" "$AGENTDECK_SRC" || { warn "agentdeck: clone failed"; return; }
    fi
  fi
  if ! command -v go >/dev/null || ! command -v node >/dev/null; then
    warn "agentdeck needs go and node — install them and re-run"
    return
  fi
  "$AGENTDECK_SRC/install.sh" >/dev/null
  ok "agentdeck installed (hooks do Claude Code: veja $AGENTDECK_SRC/hooks/settings-snippet.json)"
}

link_bin() {
  for f in "$DOTFILES"/bin/*; do
    link "$f" "$HOME/.local/bin/$(basename "$f")"
  done
}

# Claude Code: CLAUDE.md, rules e hooks viram symlink. settings.json e copiado
# (o Claude Code reescreve o arquivo e quebraria o symlink) e so quando nao existe.
setup_claude() {
  local dest="$HOME/.claude"
  mkdir -p "$dest/hooks"
  link "$DOTFILES/claude/CLAUDE.md" "$dest/CLAUDE.md"
  link "$DOTFILES/claude/rules" "$dest/rules"
  for f in "$DOTFILES"/claude/hooks/*; do
    [ -e "$f" ] || continue
    link "$f" "$dest/hooks/$(basename "$f")"
  done
  # settings.json local (gitignored) tem prioridade; senao vem do example.
  local src="$DOTFILES/claude/settings.json"
  [ -f "$src" ] || src="$DOTFILES/claude/settings.example.json"
  if [ ! -f "$dest/settings.json" ]; then
    sed "s|\$HOME|$HOME|g" "$src" > "$dest/settings.json"
    ok "copy: $dest/settings.json (from $(basename "$src"))"
  else
    info "settings.json already exists — kept the local one"
  fi
}

# Overlay privado do trabalho (settings e hooks do Grupo AMP). So roda se a
# conta do gh tiver acesso; pra qualquer outra pessoa e pulado em silencio.
WORK_REPO="${DOTFILES_WORK_REPO:-DevKayoS/dotfiles-amp}"
WORK_SRC="${DOTFILES_WORK_SRC:-$HOME/dotfiles-amp}"
setup_work_overlay() {
  if [ ! -d "$WORK_SRC/.git" ]; then
    gh repo view "$WORK_REPO" >/dev/null 2>&1 || { info "work overlay: no access to $WORK_REPO, skipping"; return; }
    gh repo clone "$WORK_REPO" "$WORK_SRC" -- -q || { warn "work overlay: clone failed"; return; }
  fi
  "$WORK_SRC/install.sh"
}

# Skills proprias + memoria ficam num repo privado separado.
CLAUDE_SKILLS_REPO="${CLAUDE_SKILLS_REPO:-DevKayoS/claude-skills}"
CLAUDE_SKILLS_SRC="${CLAUDE_SKILLS_SRC:-$HOME/claude-skills}"

setup_claude_skills() {
  if [ ! -d "$CLAUDE_SKILLS_SRC/.git" ]; then
    info "cloning claude-skills into $CLAUDE_SKILLS_SRC"
    gh repo clone "$CLAUDE_SKILLS_REPO" "$CLAUDE_SKILLS_SRC" -- -q || { warn "claude-skills: clone failed"; return; }
  fi
  "$CLAUDE_SKILLS_SRC/install.sh"
}

set_default_shell() {
  local fish_path
  fish_path="$(command -v fish)"
  local current_shell
  current_shell="$(getent passwd "$USER" | cut -d: -f7)"
  if [ "$current_shell" != "$fish_path" ]; then
    info "setting fish as default shell"
    grep -qx "$fish_path" /etc/shells || echo "$fish_path" | sudo tee -a /etc/shells >/dev/null
    chsh -s "$fish_path" || warn "chsh failed — run: chsh -s $fish_path"
  fi
}

main() {
  install_packages
  link_fish
  link "$DOTFILES/tmux/tmux.conf" "$HOME/.tmux.conf"
  link_bin
  setup_work_overlay
  setup_claude
  setup_claude_skills
  setup_agentdeck
  link "$DOTFILES/nvim" "$HOME/.config/nvim"
  setup_alacritty
  setup_fish_plugins
  set_default_shell
  command -v nvim >/dev/null || warn "neovim not installed — LazyVim needs nvim >= 0.10"
  echo
  ok "done! open a new terminal (font: FiraCode Nerd Font, installed on Windows)"
}

main "$@"
