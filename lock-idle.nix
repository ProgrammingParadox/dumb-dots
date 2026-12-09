# No idle-suspend
{
  flake.modules.nixos.hyprland = {
    security.pam.services.hyprlock = {};
  };

  flake.modules.homeManager.lock-idle = {pkgs, ...}: {
    home.packages = [pkgs.hypridle];

    programs.hyprlock = {
      enable = true;
      settings = {
        general.hide_cursor = true;
        background = [
          {
            path = "screenshot";
            blur_passes = 3;
            blur_size = 8;
            noise = 0.03;
          }
        ];
        input-field = [
          {
            monitor = "";
            size = "300, 50";
            position = "0, -80";
            halign = "center";
            valign = "center";

            font_family = "Iosevka Nerd Font";

            outline_thickness = "2";
            dots_rounding = "0";
            outer_color = "rgba(255, 255, 255, 1.0)";
            inner_color = "rgba(0, 0, 0, 0.5)";
            font_color = "rgba(255, 255, 255, 1.0)";
            rounding = "0";
          }
        ];
        label = [
          {
            monitor = "";
            text = "$TIME12";
            font_size = 64;
            font_family = "Iosevka Nerd Font";
            position = "0, 80";
            halign = "center";
            valign = "center";
          }
        ];
      };
    };

    # so it doesn't happen on KDE
    xdg.configFile."hypr/hypridle.conf".text = ''
      general {
        lock_cmd = pidof hyprlock || hyprlock
        before_sleep_cmd = loginctl lock-session
        after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
      }

      listener {
        timeout = 600
        on-timeout = loginctl lock-session
      }

      # If docked + lid closed suspends when the monitors turn off,
      # delete this listener.
      listener {
        timeout = 660
        on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
        on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
      }
    '';
  };
}
