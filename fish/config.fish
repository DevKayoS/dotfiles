set -g fish_greeting ''
set -g fish_term24bit 1

if status is-interactive; and type -q keychain; and test -f ~/.ssh/id_ed25519
    env SHELL=fish keychain --quiet --eval ~/.ssh/id_ed25519 | source
end

if type -q bat
    alias cat='bat'
else if type -q batcat
    alias cat='batcat'
end
type -q zoxide; and zoxide init fish | source
if type -q eza
    alias ls='eza --color=always --icons'
    alias ll 'eza -l -g --icons'
    alias lla 'll -a'
end

set -gx EDITOR nvim
fish_add_path -g $HOME/.local/bin

# Optional tools (fish_add_path ignores dirs that don't exist)
fish_add_path -g $HOME/.kimi-code/bin
fish_add_path -p -m $HOME/.qoder/entry
fish_add_path $HOME/.local/share/pi-node/node-v22.23.2-linux-x64/bin

# Machine-specific overrides (not tracked)
set -l local_config (dirname (status --current-filename))/config.local.fish
test -f $local_config; and source $local_config
