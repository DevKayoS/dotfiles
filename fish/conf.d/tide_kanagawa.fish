# Tide colors — Kanagawa Dragon (matches Alacritty + LazyVim)
set -g tide_pwd_bg_color 282727
set -g tide_pwd_color_anchors c5c9c5
set -g tide_pwd_color_dirs a6a69c
set -g tide_pwd_color_truncated_dirs 737c73

set -g tide_git_bg_color 8ba4b0
set -g tide_git_bg_color_unstable c4b28a
set -g tide_git_bg_color_urgent c4746e
for v in branch conflicted dirty operation staged stash untracked upstream
    set -g tide_git_color_$v 0d0c0c
end

set -g tide_time_bg_color 393836
set -g tide_time_color a6a69c
set -g tide_status_bg_color 282727
set -g tide_status_color 87a987
set -g tide_status_bg_color_failure c4746e
set -g tide_status_color_failure 0d0c0c
set -g tide_cmd_duration_bg_color c4b28a
set -g tide_cmd_duration_color 0d0c0c
set -g tide_character_color 87a987
set -g tide_character_color_failure c4746e
set -g tide_prompt_color_frame_and_connection 625e5a

# Right-prompt tool versions: Kanagawa background, black text
set -g tide_node_bg_color 87a987
set -g tide_go_bg_color 7fb4ca
set -g tide_python_bg_color e6c384
set -g tide_java_bg_color ffa066
set -g tide_rustc_bg_color e46876
set -g tide_php_bg_color 938aa9
set -g tide_ruby_bg_color c4746e
set -g tide_bun_bg_color c8c093
set -g tide_docker_bg_color 7fb4ca
set -g tide_kubectl_bg_color 8ba4b0
set -g tide_aws_bg_color ffa066
set -g tide_gcloud_bg_color 8ba4b0
set -g tide_terraform_bg_color 938aa9
set -g tide_direnv_bg_color c4b28a
set -g tide_jobs_bg_color 393836
set -g tide_jobs_color 87a987
set -g tide_context_bg_color 393836
set -g tide_context_color_default c5c9c5
set -g tide_context_color_ssh c5c9c5
set -g tide_context_color_root e46876
for item in node go python java rustc php ruby bun docker kubectl aws gcloud terraform direnv zig crystal elixir nix_shell pulumi toolbox distrobox shlvl
    set -g tide_{$item}_color 000000
end
