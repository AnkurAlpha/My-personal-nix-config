{ lib, ... }:
let
  inherit (lib) mkEnableOption genAttrs;
  appOption = category: app: {
    enable = mkEnableOption "${category}.${app}";
  };
  category = name: apps: {
    enable = mkEnableOption "the ${name} group";
  } // genAttrs apps (app: appOption name app);
in {
  options.my.apps = {
    development = category "development" [ "neovim" "cpp" "clang" "python" "java" "node" "docker" "git" "buildTools" "wget" "cowsay" "lazygit" ];
    multimedia = category "multimedia" [ "gwenview" "mpv" "vlc" "obs" "kdenlive" "blender" "inkscape" ];
    desktop = category "desktop" [ "kitty" "fish" "zellij" "yazi" "waybar" "wofi" "mako" "wpaperd" "hyprlock" "hypridle" "hypridleAutostart" "dock" "drawer" "powerMenu" "networkApplet" "clipboard" "screenshots" "audio" "brightness" "systemMonitor" "notifications" "playerctl" "networkTraffic" "temperature" ];
    internet = category "internet" [ "firefox" "vivaldi" "thunderbird" "githubDesktop" "curl" "signal" ];
    utilities = category "utilities" [ "thunar" "geany" "gparted" "meld" "joplin" "galculator" "emote" "yad" "swappy" "kate" "ytDlp"];
    systemTools = category "systemTools" [ "btop" "nvtop" "iotop" "powertop" "gdu" "duf" "dust" "ncdu" "filelight" "gnomeDisks" "smartmontools" "lmSensors" "lshw" "pciutils" "usbutils" "lsof" "nixTree" "nvd" "nixOutputMonitor" ];

    office = category "office" [ "libreoffice" "onlyoffice" "freeoffice" "okular" "pdfarranger" "xournalpp" "poppler" "hunspell" "zathura" "papers" "qpdf" "pandoc" "tesseract" "foliate" ];
    academics = category "academics" [ "rstudio" "matlab" ];
    security = category "security" [ "gnupg" "pass" "gpgAgent" ];
    appearance = category "appearance" [ "fonts" "theme" ];
  };
}
