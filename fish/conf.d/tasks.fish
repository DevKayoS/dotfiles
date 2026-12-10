# ===== Worktrees de task (várias tasks em paralelo no mesmo repo) =====
# Cada task vira um worktree isolado (branch própria, build próprio) que
# compartilha o mesmo .git, mais uma janela tmux com o claude já aberto.
#
#   task-new <branch> [base]  → cria o worktree + janela tmux e abre o claude
#   task-list                 → lista os worktrees de task ativos
#   task-done <branch>         → remove o worktree e a janela tmux (--force se sujo)

function _task_default_branch --description "Branch default do repo" --argument-names repo_root
    set -l ref (git -C $repo_root symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
    if test -n "$ref"
        string replace origin/ '' $ref
        return 0
    end
    for b in main master develop
        if git -C $repo_root show-ref --verify --quiet refs/remotes/origin/$b
            echo $b
            return 0
        end
    end
    git -C $repo_root symbolic-ref --quiet --short HEAD 2>/dev/null
end

function task-new --description "Cria worktree + janela tmux pra uma task"
    set -l branch $argv[1]
    set -l base $argv[2]
    if test -z "$branch"
        echo "uso: task-new <branch> [branch-base]   ex.: task-new LC-1234"
        return 1
    end

    set -l repo_root (git rev-parse --show-toplevel 2>/dev/null)
    if test -z "$repo_root"
        echo "✗ rode dentro de um repositório git"
        return 1
    end
    set -l repo (basename $repo_root)
    set -l sess (string replace -a -r '[.:]' '-' -- $repo)
    set -l win (string replace -a -r '[.:]' '-' -- $branch)
    set -l wt_dir ~/.worktrees/$repo/$branch

    if not test -d $wt_dir
        test -z "$base"; and set base (_task_default_branch $repo_root)
        echo "▶ criando worktree '$branch' (base: $base) em $wt_dir"
        mkdir -p ~/.worktrees/$repo
        git -C $repo_root fetch origin $base --quiet 2>/dev/null
        if git -C $repo_root show-ref --verify --quiet refs/heads/$branch
            git -C $repo_root worktree add $wt_dir $branch; or return 1
        else if git -C $repo_root show-ref --verify --quiet refs/remotes/origin/$base
            git -C $repo_root worktree add $wt_dir -b $branch origin/$base; or return 1
        else
            git -C $repo_root worktree add $wt_dir -b $branch; or return 1
        end
    else
        echo "▶ worktree '$branch' já existe — abrindo"
    end

    set -l has_win 0
    if tmux has-session -t $sess 2>/dev/null
        if tmux list-windows -t $sess -F '#W' 2>/dev/null | grep -qx -- $win
            set has_win 1
        end
    end
    if test $has_win -eq 0
        if tmux has-session -t $sess 2>/dev/null
            tmux new-window -t $sess -n $win -c $wt_dir
        else
            tmux new-session -d -s $sess -n $win -c $wt_dir
        end
        tmux send-keys -t $sess:$win 'claude-empresa; and claude' Enter
    end

    if set -q TMUX
        tmux switch-client -t $sess:$win
    else
        tmux select-window -t $sess:$win
        tmux attach-session -t $sess
    end
end

function task-list --description "Lista os worktrees de task ativos"
    set -l wts (find ~/.worktrees -mindepth 2 -maxdepth 2 -type d 2>/dev/null | sort)
    if test (count $wts) -eq 0
        echo "Nenhum worktree de task ativo."
        return 0
    end
    printf "%-22s %-22s %-11s %s\n" REPO TASK ALTERAÇÕES CAMINHO
    for wt in $wts
        set -l repo (basename (dirname $wt))
        set -l branch (basename $wt)
        set -l dirty (git -C $wt status --porcelain 2>/dev/null | wc -l | string trim)
        printf "%-22s %-22s %-11s %s\n" $repo $branch $dirty $wt
    end
end

function task-done --description "Remove o worktree e a janela tmux de uma task"
    set -l branch $argv[1]
    set -l force $argv[2]
    if test -z "$branch"
        echo "uso: task-done <branch> [--force]"
        return 1
    end
    set -l matches (find ~/.worktrees -mindepth 2 -maxdepth 2 -type d -name $branch 2>/dev/null)
    if test (count $matches) -eq 0
        echo "✗ worktree '$branch' não encontrado"
        return 1
    end
    if test (count $matches) -gt 1
        echo "✗ '$branch' existe em vários repos — remova manualmente:"
        for m in $matches
            echo "  $m"
        end
        return 1
    end
    set -l wt $matches[1]
    set -l repo (basename (dirname $wt))
    set -l repo_root (dirname (realpath (git -C $wt rev-parse --git-common-dir)))
    set -l sess (string replace -a -r '[.:]' '-' -- $repo)
    set -l win (string replace -a -r '[.:]' '-' -- $branch)

    set -l dirty (git -C $wt status --porcelain 2>/dev/null | wc -l | string trim)
    if test "$dirty" != 0; and test "$force" != --force
        echo "✗ '$branch' tem $dirty alteração(ões) não commitada(s)."
        echo "  commit/stash antes, ou force: task-done $branch --force"
        return 1
    end

    string match -q "$wt*" -- (pwd); and cd $repo_root

    set -l rmflags
    test "$force" = --force; and set rmflags --force
    if git -C $repo_root worktree remove $rmflags $wt
        echo "✓ worktree removido: $wt"
        tmux kill-window -t $sess:$win 2>/dev/null; and echo "✓ janela tmux '$win' fechada"
        echo "ℹ branch '$branch' mantida — apague se quiser: git -C $repo_root branch -D $branch"
    else
        echo "✗ falha ao remover o worktree"
        return 1
    end
end
