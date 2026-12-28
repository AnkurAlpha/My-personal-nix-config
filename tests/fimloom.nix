# Evaluate the laptop integration without downloading model weights.
{ laptop }:
let
  c = laptop.config;
  pkgs = laptop.pkgs;
  hm = c.home-manager.users.${c.my.user.name};
  fim = hm.my.neovim.fimloom;
  nvim = hm.programs.nixvim;
  disabled = (laptop.extendModules {
    modules = [ { my.localAI.fimloom.enable = false; } ];
  }).config;
in
assert c.services.ollama.enable;
assert c.services.ollama.package.drvPath == pkgs.ollama-cuda.drvPath;
assert c.services.ollama.host == "127.0.0.1";
assert c.services.ollama.port == 11434;
assert !c.services.ollama.openFirewall;
assert c.services.ollama.loadModels == [] && !c.services.ollama.syncModels;
assert fim.enable && nvim.enable;
assert fim.model == "qwen2.5-coder:7b-fimloom";
assert fim.endpoint == "http://127.0.0.1:11434";
assert pkgs.vimPlugins.fimloom-nvim.pname == "fimloom-nvim";
assert pkgs.lib.any (p: ((p.plugin or p).drvPath or null) == pkgs.vimPlugins.fimloom-nvim.drvPath) nvim.extraPlugins;
assert !disabled.services.ollama.enable;
assert !disabled.home-manager.users.${disabled.my.user.name}.my.neovim.fimloom.enable;
pkgs.runCommand "fimloom-laptop-evaluation" {} ''
  echo 'FIMLoom overlay, local CUDA service, model tag and disable switch evaluated.' > "$out"
''
