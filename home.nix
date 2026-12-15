# User config for fer, managed by Home Manager.
# Options: https://nix-community.github.io/home-manager/options.xhtml
{ pkgs, claude-code, ... }:

{
  home.username = "fer";
  home.homeDirectory = "/home/fer";
  home.stateVersion = "25.11";  # release this was first set up with; don't change

  home.packages = [
    claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.sox    # audio recording, used by Claude Code dictation
    pkgs.wofi   # app launcher (SUPER+R)
    pkgs.firefox
    pkgs.chromium  # fallback for sites that don't work in Firefox
    pkgs.transmission_4-gtk   # torrent client
    pkgs.mpv                  # video player
  ];

  # Default apps (writes ~/.config/mimeapps.list)
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";  # Claude Code login links
    };
  };

  ##############
  ## Hyprland ##
  ##############
  # Hyprland itself is installed by the system (programs.hyprland.enable).
  # Variables: https://wiki.hypr.land/Configuring/Variables/
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;

    settings = {
      monitor = ",preferred,auto,auto";

      "$mainMod" = "SUPER";
      "$terminal" = "kitty";
      "$menu" = "wofi --show drun";

      exec-once = [ "waybar" ];

      # Plain look: no gaps, no rounding, no effects
      general = {
        gaps_in = 0;
        gaps_out = 0;
        border_size = 2;
        "col.active_border" = "rgb(33ccff)";
        "col.inactive_border" = "rgb(595959)";
        layout = "dwindle";
      };
      decoration = {
        rounding = 0;
        shadow.enabled = false;
        blur.enabled = false;
      };
      animations.enabled = false;
      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        force_default_wallpaper = 0;
        background_color = "rgb(1a1a1a)";
      };

      dwindle = {
        pseudotile = true;
        preserve_split = true;
      };

      input = {
        kb_layout = "us";
        kb_variant = "altgr-intl";  # AltGr+n = ñ, AltGr+a/e/i/o/u = á é í ó ú, AltGr+/ = ¿
        repeat_rate = 40;
        repeat_delay = 250;
        follow_mouse = 1;
      };

      gesture = "3, horizontal, workspace";

      bind = [
        "$mainMod, Q, exec, $terminal"
        "$mainMod, C, killactive,"
        "$mainMod, M, exit,"
        "$mainMod, V, togglefloating,"
        "$mainMod, R, exec, $menu"
        "$mainMod, P, pseudo,"
        "$mainMod, J, togglesplit,"
        "$mainMod, F, fullscreen, 0"

        "$mainMod, left, movefocus, l"
        "$mainMod, right, movefocus, r"
        "$mainMod, up, movefocus, u"
        "$mainMod, down, movefocus, d"

        "$mainMod, S, togglespecialworkspace, magic"
        "$mainMod SHIFT, S, movetoworkspace, special:magic"

        "$mainMod, mouse_down, workspace, e+1"
        "$mainMod, mouse_up, workspace, e-1"
      ]
      # SUPER+1..0 -> workspace 1..10, SUPER+SHIFT+1..0 -> move window there
      ++ builtins.concatLists (builtins.genList (i:
        let
          ws = toString (i + 1);
          key = toString (if i == 9 then 0 else i + 1);
        in [
          "$mainMod, ${key}, workspace, ${ws}"
          "$mainMod SHIFT, ${key}, movetoworkspace, ${ws}"
        ]) 10);

      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
      ];

      # Volume and brightness keys
      bindel = [
        ",XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
        ",XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ",XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ",XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
        ",XF86MonBrightnessUp, exec, brightnessctl -e4 -n2 set 5%+"
        ",XF86MonBrightnessDown, exec, brightnessctl -e4 -n2 set 5%-"
      ];

      windowrule = [
        "suppressevent maximize, class:.*"
        "nofocus,class:^$,title:^$,xwayland:1,floating:1,fullscreen:0,pinned:0"
      ];
    };
  };

  #########
  ## Git ##
  #########
  # Written to ~/.config/git/config
  programs.git = {
    enable = true;
    settings.user = {
      name = "Fernando Herrera";
      email = "cafeherval@gmail.com";
    };
  };

  ###########
  ## Kitty ##
  ###########
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    shellIntegration.mode = null;  # keep kitty's default (automatic) shell integration
  };

  ##########
  ## Tmux ##
  ##########
  # Written to ~/.config/tmux/tmux.conf
  # Home Manager's own defaults are old; these restore tmux's built-in ones.
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    keyMode = "vi";  # tmux picks vi itself when $EDITOR contains "vi"
    clock24 = true;
    mouse = true;  # wheel scrolls the history, click selects panes, drag resizes them
  };

  ###########
  ## Papis ##
  ###########
  # Reference manager: one folder per paper (PDF + info.yaml).
  # Written to ~/.config/papis/config
  programs.papis = {
    enable = true;
    libraries.papers = {
      isDefault = true;
      settings.dir = "~/Documents/papers";  # papis' own default location
    };
  };

  ############
  ## Waybar ##
  ############
  # Only the layout is set here; the look is waybar's default style.
  programs.waybar = {
    enable = true;
    settings.main = {
      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [ "wireplumber" "network" "battery" "tray" ];

      clock.format = "{:%a %d %b  %H:%M}";
      wireplumber = {
        format = "vol {volume}%";
        format-muted = "vol muted";
      };
      network = {
        format-wifi = "{essid}";
        format-ethernet = "wired";
        format-disconnected = "offline";
        on-click = "kitty -e nmtui";
      };
      battery = {
        format = "bat {capacity}%";
        format-charging = "bat {capacity}% +";
      };
    };
  };
}
