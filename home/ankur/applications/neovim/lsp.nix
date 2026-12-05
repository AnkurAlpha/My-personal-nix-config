{ ... }: {
  # Language servers are installed by Nixvim; there is no Mason runtime fetch.
  lsp.servers = {
    lua_ls.enable = true;
    clangd.enable = true;
    pylsp.enable = true;
    bashls.enable = true;
    ts_ls.enable = true;
    cssls.enable = true;
    html.enable = true;
    jsonls.enable = true;
    jdtls.enable = true;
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
  # Keep linting on save; Rust's project-wide Clippy runs in its dev shell.
  plugins.lint = {
    enable = true;
    autoInstall.enable = true;
    autoCmd.event = "BufWritePost";
    lintersByFt = {
      c = [ "cppcheck" ];
      cpp = [ "cppcheck" ];
      python = [ "ruff" ];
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
    })
  '';
}
