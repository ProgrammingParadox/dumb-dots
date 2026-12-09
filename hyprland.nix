{
  inputs,
  config,
  ...
}: let
  user = config.my.username;
  hm = config.flake.modules.homeManager;
in {
  flake.modules.nixos.hyprland = {
    programs.hyprland.enable = true; # also installs xdg-desktop-portal-hyprland
    environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron/Chromium on Wayland
    services.udisks2.enable = true; # for udiskie

    home-manager.users.${user}.imports = [
      hm.hyprland
      hm.quickshell
      hm.powermenu
      hm.lock-idle
      hm.foot
    ];
  };

  flake.modules.homeManager.hyprland = {pkgs, ...}: {
    home.packages = with pkgs; [
      grimblast
      wl-clipboard
      clipse
      udiskie
      brightnessctl
      playerctl
      networkmanagerapplet
      hyprpolkitagent
    ];

    xdg.configFile."hypr/plugins/split-monitor-workspaces".source =
      inputs.split-monitor-workspaces;

    programs.fuzzel = {
      enable = true;
      settings.main.font = "Iosevka Nerd Font:size=12";
    };
    services.mako.enable = true; # notifications

    wayland.windowManager.hyprland = {
      enable = true;
      package = null; # use the NixOS module's packages
      portalPackage = null;
      systemd.variables = ["--all"];
      configType = "lua";
      extraConfig = builtins.readFile ./hyprland.lua;
    };
  };
}
