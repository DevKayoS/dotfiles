# ===== Claude Code account switcher =====
# NÃO seta ANTHROPIC_* globalmente. Default = conta pessoal.
# Pra usar a chave da empresa: `claude-empresa` antes de rodar `claude`.

function _claude_unset --description "Limpa variáveis de rota do Claude Code"
    set -e ANTHROPIC_API_KEY
    set -e ANTHROPIC_AUTH_TOKEN
    set -e ANTHROPIC_BASE_URL
    set -e ANTHROPIC_MODEL
    set -e CLAUDE_CODE_USE_BEDROCK
    set -e CLAUDE_CODE_USE_VERTEX
end

function claude-pessoal --description "Claude Code: conta pessoal (assinatura)"
    _claude_unset
    echo "→ Modo: conta pessoal. Rode 'claude' e use /login se necessário."
end

function claude-empresa --description "Claude Code: conta da empresa (proxy local)"
    _claude_unset
    set -l keyfile ~/.config/claude/empresa.key
    if not test -r "$keyfile"
        echo "✗ Token não encontrado em $keyfile"
        return 1
    end
    set -gx ANTHROPIC_BASE_URL "http://localhost:20128/v1"
    set -gx ANTHROPIC_API_KEY (string trim < "$keyfile")
    echo "→ Modo: empresa ($ANTHROPIC_BASE_URL)"
end

function claudef --description "Claude Code via OmniRoute (combo claude-fallback)"
    # Reaproveita a credencial já presente no shell; só cai pro keyfile se não houver.
    if not set -q ANTHROPIC_API_KEY
        set -l keyfile ~/.config/claude/empresa.key
        if not test -r "$keyfile"
            echo "✗ Sem ANTHROPIC_API_KEY no ambiente e token não encontrado em $keyfile"
            return 1
        end
        set -gx ANTHROPIC_API_KEY (string trim < "$keyfile")
    end
    set -gx ANTHROPIC_BASE_URL "http://localhost:20128/v1"
    claude --model claude-fallback $argv
end

function claude-status --description "Mostra a rota atual do Claude Code"
    if set -q ANTHROPIC_BASE_URL
        echo "BASE_URL  : $ANTHROPIC_BASE_URL"
    else
        echo "BASE_URL  : <padrão Anthropic>"
    end
    set -q ANTHROPIC_AUTH_TOKEN; and echo "AUTH_TOKEN: setado"; or echo "AUTH_TOKEN: não setado"
    set -q ANTHROPIC_API_KEY; and echo "API_KEY   : setado"; or echo "API_KEY   : não setado"
end
