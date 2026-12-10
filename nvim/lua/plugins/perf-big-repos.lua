return {
  {
    "neovim/nvim-lspconfig",
    init = function()
      -- WSL sem fswatch/inotifywait: o fallback do vim.lsp._watchfiles cai em
      -- polling e varre a arvore inteira a cada 2s. Num monorepo grande isso e
      -- 87k arquivos. Nao afeta completion/hover/definicao -- so o aviso de
      -- arquivo alterado fora do nvim (git checkout, npm install), que passa a
      -- exigir :LspRestart.
      require("vim.lsp._watchfiles")._watchfunc = function()
        return function() end
      end
    end,
    opts = {
      servers = {
        -- Backend Node, sem tailwind no package.json.
        tailwindcss = { enabled = false },
        vtsls = {
          settings = {
            typescript = {
              preferences = {
                -- Medido no TS 5.9.3 (AutoImportProviderProject):
                --  "off"  -> zero auto-import de pacote (so de arquivo local).
                --  "auto" -> aborta se mais de 10 dependencias do package.json
                --            ainda nao estiverem no programa (maxDependencies
                --            = 10). um repo grande chega a 18 nessa situacao, logo
                --            "auto" tambem da zero.
                --  "on"   -> unico modo que devolve candidato de pacote aqui.
                -- Custo do "on" e menor do que parece: as entrypoints ja
                -- presentes no programa sao filtradas, entao so as ~18 nao
                -- usadas entram, com diagnostics/lib/types desligados.
                includePackageJsonAutoImports = "on",
              },
              tsserver = {
                -- Medido: o projeto segura ~2,1GB de heap. Teto abaixo disso
                -- poe o V8 em GC permanente e a CPU vai de ~120% pra ~200%.
                maxTsServerMemory = 4096,
              },
              -- Inlay hint dispara request no tsserver a cada render.
              inlayHints = {
                parameterNames = { enabled = "none" },
                parameterTypes = { enabled = false },
                variableTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = false },
                functionLikeReturnTypes = { enabled = false },
                enumMemberValues = { enabled = false },
              },
            },
          },
        },
      },
    },
  },
}
