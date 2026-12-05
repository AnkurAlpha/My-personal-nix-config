{ ... }: {
  # Language servers are installed by Nixvim; there is no Mason runtime fetch.
  lsp.servers = {
    lua_ls.enable = true;
    clangd.enable = true;
    # BasedPyright handles Python completion/type analysis; Ruff handles live lint.
    basedpyright = {
      enable = true;
      config.settings.basedpyright = {
        disableOrganizeImports = true;
        analysis = {
          typeCheckingMode = "basic";
          diagnosticMode = "openFilesOnly";
        };
      };
    };
    ruff.enable = true;
    bashls.enable = true;
    ts_ls.enable = true;
    cssls.enable = true;
    html.enable = true;
    jsonls.enable = true;
    jdtls.enable = true;
    nixd.enable = true;
    fish_lsp.enable = true;
    yamlls.enable = true;
    marksman.enable = true;
    rust_analyzer = {
      enable = true;
      # Prefer the project's pinned toolchain when supplied by nix develop.
      packageFallback = true;
    };
  };

  # Nixvim installs the declared tools from the locked Nixpkgs input.
  # No Mason registry or runtime downloads are needed.
  plugins.conform-nvim = {
    enable = true;
    autoInstall.enable = true;
    settings = {
      formatters_by_ft = {
        c = [ "clang_format" ];
        cpp = [ "clang_format" ];
        python = [ "ruff_format" ];
        java = [ "google-java-format" ];
        lua = [ "stylua" ];
        sh = [ "shfmt" ];
        bash = [ "shfmt" ];
        fish = [ "fish_indent" ];
        nix = [ "nixfmt" ];
        rust = [ "rustfmt" ];
        javascript = [ "prettier" ];
        javascriptreact = [ "prettier" ];
        typescript = [ "prettier" ];
        typescriptreact = [ "prettier" ];
        html = [ "prettier" ];
        css = [ "prettier" ];
        scss = [ "prettier" ];
        less = [ "prettier" ];
        json = [ "prettier" ];
        jsonc = [ "prettier" ];
        yaml = [ "prettier" ];
        markdown = [ "prettier" ];
      };
      default_format_opts.lsp_format = "fallback";
      format_on_save = {
        timeout_ms = 3000;
        lsp_format = "fallback";
      };
    };
  };

  # External lint diagnostics complement the existing LSP diagnostics.
  # Lint on opening/saving, not every keystroke (especially Java and C/C++).
  # Python uses Ruff's native live LSP instead of duplicate nvim-lint diagnostics.
  # Rust's project-wide checks use the project toolchain from its dev shell.
  plugins.lint = {
    enable = true;
    autoInstall.enable = true;
    autoCmd.event = [ "BufReadPost" "BufWritePost" ];
    lintersByFt = {
      c = [ "cppcheck" ];
      cpp = [ "cppcheck" ];
      java = [ "checkstyle" ];
      lua = [ "luacheck" ];
      sh = [ "shellcheck" ];
      bash = [ "shellcheck" ];
      fish = [ "fish" ];
      nix = [ "statix" "deadnix" ];
      javascript = [ "biomejs" ];
      javascriptreact = [ "biomejs" ];
      typescript = [ "biomejs" ];
      typescriptreact = [ "biomejs" ];
      html = [ "htmlhint" ];
      css = [ "biomejs" ];
      json = [ "biomejs" ];
      jsonc = [ "biomejs" ];
      yaml = [ "yamllint" ];
      markdown = [ "markdownlint" ];
    };
  };

  extraConfigLua = ''
    vim.diagnostic.config({
      float = { focusable = false, style = "minimal", border = "rounded", source = "always" },
      severity_sort = true,
      virtual_text = { spacing = 2, source = "if_many" },
      underline = true,
      signs = true,
      update_in_insert = true,
    })

    -- Let BasedPyright provide Python hover documentation, not Ruff.
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("AnkurLspDiagnostics", { clear = true }),
      callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.name == "ruff" then
          client.server_capabilities.hoverProvider = false
        end
      end,
    })
  '';
}
