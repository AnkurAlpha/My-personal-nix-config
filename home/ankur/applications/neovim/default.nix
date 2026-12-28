{ lib, pkgs, osConfig, config, fimloomPackage, smoothcursorSrc, neominimapSrc, nvimEmmetSrc, vimReactSnippetsSrc, ... }:
let
active = osConfig.my.apps.development.enable && osConfig.my.apps.development.neovim.enable;
fim = config.my.neovim.fimloom;
smoothcursorPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "SmoothCursor.nvim";
    version = "garuda-pinned";
    src = smoothcursorSrc;
};
neoMinimapPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "neominimap.nvim";
    version = "3.16.0";
    src = neominimapSrc;
};
in
{
    options.my.neovim.fimloom = {
        enable = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Install the standalone FIMLoom Nix package and enable inline completion.";
        };
        model = lib.mkOption {
            type = lib.types.str;
            default = "qwen2.5-coder:7b-fimloom";
            description = "Ollama model name created by fimloom-model-setup.";
        };
        endpoint = lib.mkOption {
            type = lib.types.str;
            default = "http://127.0.0.1:11434";
            description = "URL of the local Ollama server.";
        };
    };

    config = lib.mkIf active {
        programs.nixvim = {
            _module.args = { inherit nvimEmmetSrc vimReactSnippetsSrc; };
            enable = true;
            defaultEditor = true;
            viAlias = true;
            vimAlias = true;

            imports = [ ./options.nix ./keymaps.nix ./theme.nix ./plugins.nix ./lsp.nix ./completion.nix ./dashboard.nix ./statusline.nix ./snippets.nix ./webdev-extras.nix ];

            extraPackages = with pkgs; [ ripgrep fd git curl ];

            # Nixvim only loads the already-packaged derivation onto runtimepath.
            # No Nixvim FIMLoom module or Nixpkgs plugin-set entry is required.
            extraPlugins =
                (lib.optionals fim.enable [ fimloomPackage ])
                ++ [ smoothcursorPlugin neoMinimapPlugin ];
            # Control suggestions, not the systemd-owned Ollama service.
            keymaps = lib.optionals fim.enable [
                { mode = "n"; key = "<leader>i"; action = "<cmd>FIMLoom enable<CR>"; }
                { mode = "n"; key = "<leader>I"; action = "<cmd>FIMLoom disable<CR>"; }
            ];
            extraConfigLuaPost = lib.optionalString fim.enable ''
                -- The upstream Nix package is pinned via flake.lock; no runtime Git clone.
                -- Ollama is owned by systemd, not by Neovim.
                require("fimloom").setup({
                        enabled = true,
                        provider = "ollama",
                        endpoint = ${builtins.toJSON fim.endpoint},
                        model = ${builtins.toJSON fim.model},
                        transport = { request_timeout_ms = 120000 },
                        completion = {
                            auto_trigger = true,
                            debounce_ms = 250,
                            trim_trailing_blank_lines = true,
                            preserve_matching_prefix = true,
                            generation = { max_tokens = 128, temperature = 0.0 },
                        },
                        ui = { suggestion = { fg = "#808080", ctermfg = 244, italic = false } },
                        server = {
                            auto_start = false,
                            auto_stop = false,
                        },
                })
            '';
        };
    };
}
