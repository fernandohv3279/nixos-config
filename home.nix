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
    pkgs.hyprlauncher  # app launcher (SUPER+R)
    pkgs.firefox
    pkgs.chromium  # fallback for sites that don't work in Firefox
    pkgs.transmission_4-gtk   # torrent client
    pkgs.mpv                  # video player
    pkgs.wl-clipboard         # wl-copy / wl-paste: clipboard from the terminal
    pkgs.kdePackages.dolphin  # file manager
    pkgs.tree                 # show a folder's contents as a tree
    pkgs.file                 # detect file types; vis runs it for files without a known extension
  ];

  # Desktop helpers
  services.hyprpolkitagent.enable = true;  # password prompt when an app needs admin rights (starts with Hyprland)
  services.mako = {                        # notifications, top-right, click to dismiss (starts on the first one)
    enable = true;
    # "Do not disturb": hide notifications while this mode is on (toggled from waybar)
    settings."mode=do-not-disturb".invisible = 1;
  };
  services.hyprsunset = {                  # night light: warmer screen in the evening
    enable = true;
    settings.profile = [
      { time = "5:00";  identity = true; }      # normal colors from 7:00
      { time = "18:00"; temperature = 4000; }   # warm (4000 K) from 20:00
    ];
  };
  services.cliphist.enable = true;         # clipboard history; SUPER+SHIFT+V opens it (see Hyprland binds)

  # Default apps (writes ~/.config/mimeapps.list)
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";  # Claude Code login links
      "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
      "inode/directory" = "org.kde.dolphin.desktop";  # zathura's comic-book reader also claims folders

      # Images: imv-dir opens the image plus the rest of its folder (arrows to flip)
      "image/png" = "imv-dir.desktop";
      "image/jpeg" = "imv-dir.desktop";
      "image/gif" = "imv-dir.desktop";
      "image/webp" = "imv-dir.desktop";
      "image/bmp" = "imv-dir.desktop";
      "image/tiff" = "imv-dir.desktop";
      "image/svg+xml" = "imv-dir.desktop";
      "image/avif" = "imv-dir.desktop";
      "image/heif" = "imv-dir.desktop";
    };
  };

  ##############
  ## Hyprland ##
  ##############
  # Hyprland itself is installed by the system (programs.hyprland.enable).
  # Variables: https://wiki.hypr.land/Configuring/Variables/
  # Start it after logging in on the console with: start-hyprland
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";  # Hyprland 0.57+ only reads ~/.config/hypr/hyprland.lua

    # Each attribute becomes an hl.<name>(...) call.
    settings = {
      monitor = {
        output = "";  # any monitor
        mode = "preferred";
        position = "auto";
        scale = "auto";
      };

      config = {
        # Plain look: no gaps, no rounding, no effects
        general = {
          gaps_in = 0;
          gaps_out = 0;
          border_size = 2;
          col = {
            active_border = "rgb(33ccff)";
            inactive_border = "rgb(595959)";
          };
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
          preserve_split = true;
        };

        input = {
          kb_layout = "us";
          kb_variant = "altgr-intl";  # AltGr+n = ñ, AltGr+a/e/i/o/u = á é í ó ú, AltGr+/ = ¿
          repeat_rate = 40;
          repeat_delay = 250;
          follow_mouse = 1;
        };
      };

      gesture = {
        fingers = 3;
        direction = "horizontal";
        action = "workspace";
      };

      window_rule = [
        {
          name = "suppress-maximize-events";
          match.class = ".*";
          suppress_event = "maximize";
        }
        {
          name = "fix-xwayland-drags";
          match = {
            class = "^$";
            title = "^$";
            xwayland = true;
            float = true;
            fullscreen = false;
            pin = false;
          };
          no_focus = true;
        }
      ];
    };

    # Autostart and key bindings, in plain Lua.
    extraConfig = ''
      hl.on("hyprland.start", function()
        hl.exec_cmd("waybar")
      end)

      local mainMod  = "SUPER"
      local terminal = "kitty"
      local menu     = "hyprlauncher"
      local fileManager = "dolphin"

      hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
      hl.bind(mainMod .. " + C", hl.dsp.window.close())
      hl.bind(mainMod .. " + M", hl.dsp.exit())
      hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
      hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
      -- Clipboard history: pick an entry and it is copied again
      hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("cliphist list | hyprlauncher --dmenu | cliphist decode | wl-copy"))
      hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
      hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
      hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

      hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
      hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

      hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
      hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

      hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
      hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

      -- SUPER+1..0 -> workspace 1..10, SUPER+SHIFT+1..0 -> move window there
      for i = 1, 10 do
        local key = i % 10
        hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
        hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
      end

      -- SUPER + left/right drag: move/resize windows
      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      -- Volume and brightness keys (work on the lock screen, repeat when held)
      local media = { locked = true, repeating = true }
      hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
      hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), media)
      hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), media)
      hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), media)
      hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), media)
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), media)
    '';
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

  #############
  ## Zathura ##
  #############
  # Keyboard-driven PDF reader (vi-style keys). Config would go to ~/.config/zathura/zathurarc
  programs.zathura.enable = true;

  #########
  ## Imv ##
  #########
  # Minimal image viewer: left/right = previous/next, up/down or i/o = zoom,
  # h/j/k/l = pan, Ctrl+R = rotate, r = reset view, f = fullscreen, q = quit.
  # Written to ~/.config/imv/config
  programs.imv = {
    enable = true;
    # imv's built-in keys have no rotation (only its sample config does), so add it
    settings.binds."<Ctrl+r>" = "rotate by 90";  # clockwise
  };

  ###########
  ## Papis ##
  ###########
  # Reference manager: one folder per paper (PDF + info.yaml).
  # Written to ~/.config/papis/config
  programs.papis = {
    enable = true;
    settings.add-file-name = "{doc[ref]}";  # name added PDFs after the citation key
    settings.use-git = true;                # papis commits its own changes to the library repo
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
      modules-right = [ "custom/notifications" "wireplumber" "network" "battery" "tray" ];

      clock.format = "{:%a %d %b  %H:%M}";
      # Click to toggle mako's do-not-disturb mode; signal 8 refreshes the label
      "custom/notifications" = {
        exec = "makoctl mode | grep -qx do-not-disturb && echo 'notif off' || echo 'notif on'";
        on-click = "makoctl mode -t do-not-disturb && pkill -RTMIN+8 waybar";
        signal = 8;
      };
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
