{ lib, pkgs, ... }: {
  # All active mappings from Garuda's lua/Ankur/remap.lua. FIMLoom's two
  # mappings are registered conditionally in default.nix with the plugin.
  # Dependencies for the legacy shortcuts, installed by Nix (not Lazy/Mason).
  plugins.markdown-preview.enable = true;
  extraPlugins = [ pkgs.vimPlugins.cellular-automaton-nvim ];
  extraPackages = with pkgs; [ tmux zellij wl-clipboard xdg-utils coreutils ];

    keymaps = [
  { mode = "n"; key = "<leader>mm"; action = "<cmd>Neominimap Toggle<CR>"; options.desc = "Toggle minimap"; }
  { mode = "n"; key = "<leader>mo"; action = "<cmd>Neominimap Enable<CR>"; options.desc = "Open minimap"; }
  { mode = "n"; key = "<leader>mc"; action = "<cmd>Neominimap Disable<CR>"; options.desc = "Close minimap"; }
  { mode = "n"; key = "<leader>mf"; action = "<cmd>Neominimap ToggleFocus<CR>"; options.desc = "Focus minimap"; }
    { mode = "n"; key = "<leader>gs"; action = "<cmd>Git<CR>"; options.desc = "Open Git status"; }
    { mode = "n"; key = "<leader>mt"; action = "<cmd>RenderMarkdown toggle<CR>"; options.desc = "Toggle Markdown rendering"; }
    { mode = "n"; key = "<leader>w"; action = "<cmd>w<CR>"; }
    { mode = "n"; key = "<leader>q"; action = "<cmd>q!<CR>"; }
    { mode = "n"; key = "<leader>pv"; action = "<cmd>NvimTreeToggle<CR>"; }
    { mode = "n"; key = "<leader>pf"; action = "<cmd>Telescope find_files<CR>"; }
    { mode = "n"; key = "<leader>ff"; action = "<cmd>Telescope git_files<CR>"; }
    { mode = "n"; key = "<leader>fg"; action = "<cmd>Telescope live_grep<CR>"; }
    { mode = "n"; key = "<leader>fb"; action = "<cmd>Telescope buffers<CR>"; }
    { mode = "n"; key = "<leader>fh"; action = "<cmd>Telescope help_tags<CR>"; }
    { mode = "n"; key = "<leader>fm"; action = "<cmd>Telescope man_pages<CR>"; }
    { mode = "n"; key = "<leader>u"; action = "<cmd>UndotreeToggle<CR>"; }
    { mode = "n"; key = "<leader>nf"; action = "<cmd>Neogen func<CR>"; options.desc = "Generate function documentation"; }
    { mode = "n"; key = "<leader>nt"; action = "<cmd>Neogen type<CR>"; options.desc = "Generate type documentation"; }
    { mode = "n"; key = "<leader>tt"; action = "<cmd>Trouble diagnostics toggle<CR>"; options.desc = "Toggle Trouble diagnostics"; }
    { mode = "n"; key = "<C-t>"; action = "<cmd>ToggleTerm<CR>"; }
    { mode = "n"; key = "<C-s>"; action = "<cmd>vsplit<CR><C-w>w"; }
    { mode = "n"; key = "<C-n>"; action = "<cmd>split<CR><C-w>w"; }
    { mode = "n"; key = "<C-h>"; action = "<cmd>nohlsearch<CR>"; }
    { mode = "n"; key = "<leader>f"; action = "<cmd>lua require('conform').format({ async = true, lsp_format = 'fallback' })<CR>"; options.desc = "Format buffer with Conform or LSP"; }
    { mode = "n"; key = "<leader>lf"; action = "<cmd>Lspsaga finder<CR>"; }
    { mode = "n"; key = "<leader>lo"; action = "<cmd>Lspsaga outline<CR>"; }
    { mode = "n"; key = "<leader>la"; action = "<cmd>Lspsaga code_action<CR>"; }
    { mode = "n"; key = "<C-k>"; action = "<cmd>cnext<CR>zz"; }
    { mode = "n"; key = "<C-j>"; action = "<cmd>cprev<CR>zz"; }
    { mode = "n"; key = "<leader>k"; action = "<cmd>lnext<CR>zz"; }
    { mode = "n"; key = "<leader>j"; action = "<cmd>lprev<CR>zz"; }
    { mode = "n"; key = "<C-d>"; action = "<C-d>zz"; }
    { mode = "n"; key = "<C-u>"; action = "<C-u>zz"; }
    { mode = "n"; key = "n"; action = "nzzzv"; }
    { mode = "n"; key = "N"; action = "Nzzzv"; }
    { mode = "v"; key = "J"; action = ":m '>+1<CR>gv=gv"; }
    { mode = "v"; key = "K"; action = ":m '<-2<CR>gv=gv"; }
    { mode = "n"; key = "J"; action = "mzJ`z"; }
    { mode = "x"; key = "<leader>p"; action = ''"_dP''; }
    { mode = [ "n" "v" ]; key = "<leader>y"; action = ''"+y''; }
    { mode = "n"; key = "<leader>Y"; action = ''"+Y''; }
    { mode = [ "n" "v" ]; key = "<leader>d"; action = ''"_d''; }
    { mode = "i"; key = "<C-c>"; action = "<Esc>"; }
    { mode = "n"; key = "Q"; action = "<Nop>"; }
    { mode = "n"; key = "<leader>x"; action = "<cmd>!chmod +x %<CR>"; options.silent = true; }
    { mode = "n"; key = "<leader>mr"; action = "<cmd>CellularAutomaton make_it_rain<CR>"; }
    { mode = "n"; key = "<leader>mp"; action = "<cmd>MarkdownPreviewToggle<CR>"; }

    { mode = "n"; key = "<leader>mP"; action = "<cmd>MarkdownPreviewStop<CR>"; options.desc = "Stop browser Markdown preview"; }
    { mode = "n"; key = "<M-H>"; action = "<cmd>copen<CR>"; options.desc = "Open quickfix list"; }
    { mode = "n"; key = "<M-N>"; action = "<cmd>cnext<CR>"; options.desc = "Next quickfix item"; }
    { mode = "n"; key = "<M-P>"; action = "<cmd>cprev<CR>"; options.desc = "Previous quickfix item"; }
    { mode = "n"; key = "<M-C>"; action = "<cmd>cclose<CR>"; options.desc = "Close quickfix list"; }
    { mode = "n"; key = "<leader>s"; action = '':%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>''; options.desc = "Replace word under cursor in buffer"; }
    {
      mode = "n";
      key = "<C-f>";
      options = { silent = true; desc = "Open terminal session manager"; };
      action = lib.nixvim.mkRaw ''
        function()
          local cmd
          if vim.env.TMUX and vim.env.TMUX ~= "" then
            if vim.fn.executable("tmux-sessionizer") == 1 then
              cmd = { "tmux", "new-window", "tmux-sessionizer" }
            else
              cmd = { "tmux", "choose-tree", "-s" }
            end
          elseif vim.env.ZELLIJ and vim.env.ZELLIJ ~= "" then
            cmd = { "zellij", "action", "launch-or-focus-plugin", "zellij:session-manager", "--floating" }
          else
            vim.notify("Open Neovim inside tmux or Zellij to manage sessions.", vim.log.levels.INFO)
            return
          end
          vim.system(cmd, { text = true }, vim.schedule_wrap(function(result)
            if result.code ~= 0 then
              vim.notify("Session manager: " .. (result.stderr or ""), vim.log.levels.WARN)
            end
          end))
        end
      '';
    }
    ];
}
