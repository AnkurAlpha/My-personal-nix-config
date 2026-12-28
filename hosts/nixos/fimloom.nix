# This laptop uses its dedicated NVIDIA GPU for local FIMLoom completions.
{ config, lib, pkgs, ... }:
let
  cfg = config.my.localAI.fimloom;
in
{
  options.my.localAI.fimloom.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Enable FIMLoom and the laptop's local CUDA Ollama service.";
  };

  config = lib.mkIf cfg.enable {
    services.ollama = {
      enable = true;
      # NixOS 26.05 removed services.ollama.acceleration.
      package = pkgs.ollama-cuda;
      host = "127.0.0.1";
      port = 11434;
      openFirewall = false;
      # The recommended FIM model is imported locally, not pulled from a
      # registry. Never remove any existing Ollama models.
      loadModels = [];
      syncModels = false;
    };

    home-manager.users.${config.my.user.name}.my.neovim.fimloom.enable = true;

    environment.systemPackages = [
      (pkgs.writeShellApplication {
        name = "fimloom-model-setup";
        runtimeInputs = [ pkgs.curl pkgs.coreutils config.services.ollama.package ];
        text = builtins.readFile ./fimloom-model-setup.sh;
      })
    ];
  };
}
