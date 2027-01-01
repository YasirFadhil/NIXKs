{lib, ...}: let
  lua = lib.generators.mkLuaInline;

  workspaceBinds = builtins.concatLists (builtins.genList (
      i: let
        ws = i + 1;
        key = toString (lib.mod ws 10);
      in [
        {
          _args = [
            (lua "mod .. \" + ${key}\"")
            (lua "hl.dsp.focus({ workspace = \"${toString ws}\" })")
          ];
        }
        {
          _args = [
            (lua "mod .. \" + SHIFT + ${key}\"")
            (lua "hl.dsp.window.move({ workspace = \"${toString ws}\" })")
          ];
        }
      ]
    )
    10);

  bind = key: dispatcher: flags: {
    _args =
      [
        key
        (lua dispatcher)
      ]
      ++ lib.optional (flags != {}) flags;
  };

  commandBind = key: command: flags:
    bind key "hl.dsp.exec_cmd(${builtins.toJSON command})" flags;

  repeating = {repeating = true;};
  locked = {locked = true;};

  powerToggle = ''
    function()
      if _G.power_busy then return end
      _G.power_busy = true
      hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "toggle" }))
      end, { timeout = 500, type = "oneshot" })
      hl.timer(function()
        _G.power_busy = false
      end, { timeout = 1200, type = "oneshot" })
    end
  '';
in {
  imports = [
    ./modules/hyprlock.nix
    ./modules/hypridle.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";
    systemd.enable = false;

    importantPrefixes = [
      "curve"
      "monitor"
      "config"
      "device"
      "env"
      "gesture"
      "window_rule"
      "layer_rule"
      "bind"
      "animation"
      "on"
    ];

    settings = {
      # Lua local variable: local mod = "SUPER"
      mod._var = "SUPER";

      # Monitor rules become hl.monitor({...}) calls.
      monitor = [
        {
          output = "eDP-1";
          mode = "1366x768@60";
          position = "0x0";
          scale = 1;
        }
        {
          output = "DP-1";
          mode = "1920x1080@60";
          position = "1366x0";
          scale = 1.2;
        }
        {
          output = "DP-2";
          mode = "1920x1080@60";
          position = "3286x0";
          scale = 1;
        }
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = 1;
        }
      ];

      # Positional API calls: hl.env("NAME", "VALUE")
      env = [
        {_args = ["XCURSOR_SIZE" "24"];}
        {_args = ["HYPRCURSOR_SIZE" "24"];}
      ];

      # Native Lua config table: hl.config({...})
      config = {
        general = {
          gaps_in = 5;
          gaps_out = 20;
          border_size = 0;
          col = {
            active_border = {
              colors = ["rgba(33ccffee)" "rgba(00ff99ee)"];
              angle = 45;
            };
            inactive_border = "rgba(595959aa)";
          };
          resize_on_border = false;
          allow_tearing = false;
          # layout = "scrolling";
          layout = "dwindle";
        };

        xwayland = {
          force_zero_scaling = true;
        };

        input = {
          kb_layout = "us";
          kb_variant = "";
          kb_model = "";
          kb_options = "";
          kb_rules = "";
          follow_mouse = 1;
          sensitivity = 0;
          touchpad.natural_scroll = true;
        };

        decoration = {
          rounding = 12;
          rounding_power = 2;
          active_opacity = 0.94;
          inactive_opacity = 0.96;
          blur = {
            enabled = true;
            size = 4;
            passes = 2;
            vibrancy = 0.1696;
          };
          shadow = {
            enabled = false;
            range = 4;
            render_power = 3;
            color = "rgba(1a1a1aee)";
          };
        };

        dwindle.preserve_split = true;
        master.new_status = "master";

        scrolling = {
          column_width = 0.89;
          fullscreen_on_one_column = false;
        };

        misc = {
          force_default_wallpaper = -1;
          disable_hyprland_logo = false;
        };
      };

      # Curves: hl.curve(name, definition)
      curve = [
        {
          _args = [
            "easeOutQuint"
            {
              type = "bezier";
              points = [[0.23 1.0] [0.32 1.0]];
            }
          ];
        }
        {
          _args = [
            "easeInOutCubic"
            {
              type = "bezier";
              points = [[0.65 0.05] [0.36 1.0]];
            }
          ];
        }
        {
          _args = [
            "linear"
            {
              type = "bezier";
              points = [[0.0 0.0] [1.0 1.0]];
            }
          ];
        }
        {
          _args = [
            "almostLinear"
            {
              type = "bezier";
              points = [[0.5 0.5] [0.75 1.0]];
            }
          ];
        }
        {
          _args = [
            "quick"
            {
              type = "bezier";
              points = [[0.15 0.0] [0.1 1.0]];
            }
          ];
        }
        {
          _args = [
            "easy"
            {
              type = "spring";
              mass = 1;
              stiffness = 238.1191;
              damping = 24.21279333;
            }
          ];
        }
      ];

      # Each list item becomes an hl.animation({...}) call.
      animation = [
        {
          leaf = "global";
          enabled = true;
          speed = 10;
          bezier = "default";
        }
        {
          leaf = "border";
          enabled = true;
          speed = 5.39;
          bezier = "easeOutQuint";
        }
        {
          leaf = "windows";
          enabled = true;
          speed = 4.79;
          spring = "easy";
        }
        {
          leaf = "windowsIn";
          enabled = true;
          speed = 4.1;
          spring = "easy";
          style = "popin 87%";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 1.49;
          bezier = "linear";
          style = "popin 87%";
        }
        {
          leaf = "fadeIn";
          enabled = true;
          speed = 1.73;
          bezier = "almostLinear";
        }
        {
          leaf = "fadeOut";
          enabled = true;
          speed = 1.46;
          bezier = "almostLinear";
        }
        {
          leaf = "fade";
          enabled = true;
          speed = 3.03;
          bezier = "quick";
        }
        {
          leaf = "layers";
          enabled = true;
          speed = 3.81;
          bezier = "easeOutQuint";
        }
        {
          leaf = "layersIn";
          enabled = true;
          speed = 4;
          bezier = "easeOutQuint";
          style = "fade";
        }
        {
          leaf = "layersOut";
          enabled = true;
          speed = 1.5;
          bezier = "linear";
          style = "fade";
        }
        {
          leaf = "fadeLayersIn";
          enabled = true;
          speed = 1.79;
          bezier = "almostLinear";
        }
        {
          leaf = "fadeLayersOut";
          enabled = true;
          speed = 1.39;
          bezier = "almostLinear";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 1.9;
          bezier = "almostLinear";
          style = "slide";
        }
        {
          leaf = "workspacesIn";
          enabled = true;
          speed = 1.9;
          bezier = "almostLinear";
          style = "slide";
        }
        {
          leaf = "workspacesOut";
          enabled = true;
          speed = 1.9;
          bezier = "almostLinear";
          style = "slide";
        }
        {
          leaf = "zoomFactor";
          enabled = true;
          speed = 7;
          bezier = "quick";
        }
      ];

      device = [
        {
          name = "epic-mouse-v1";
          sensitivity = -0.5;
        }
      ];

      gesture = [
        {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        }
      ];

      # Native named window rules.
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
          no_initial_focus = true;
        }
        {
          name = "move-hyprland-run";
          match.class = "hyprland-run";
          float = true;
          move = "20 monitor_h-120";
        }
      ];

      layer_rule = [
        {
          name = "quickshell-blur";
          match.namespace = "^quickshell:.*$";
          blur = true;
          ignore_alpha = 0.3;
        }
      ];

      # Startup hook. exec_cmd is asynchronous and does not block the event loop.
      on = {
        _args = [
          "hyprland.start"
          (lua ''
            function()
              hl.exec_cmd("awww-daemon")
              hl.exec_cmd("bash -c 'source ~/.config/quickshell/state/icon-theme.env 2>/dev/null; export QS_ICON_THEME; exec qs -n'")
              hl.exec_cmd("wl-paste --type text --watch cliphist store")
              hl.exec_cmd("wl-paste --type image --watch cliphist store")
            end
          '')
        ];
      };

      bind =
        [
          # Window controls
          (bind (lua "mod .. \" + T\"") "hl.dsp.exec_cmd(\"kitty\")" {})
          (bind (lua "mod .. \" + Q\"") "hl.dsp.window.close()" repeating)
          (bind (lua "mod .. \" + F\"") "hl.dsp.window.fullscreen()" {})
          (bind (lua "mod .. \" + ALT + F\"") "hl.dsp.window.float({ action = \"toggle\" })" {})
          (bind (lua "mod .. \" + ALT + P\"") "hl.dsp.window.pseudo()" {})
          (bind (lua "mod .. \" + M\"")
            "hl.dsp.exec_cmd(\"sh -lc 'command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch \\\\\\\"hl.dsp.exit()\\\\\\\"'\")" {})

          # Window navigation and layout
          (bind (lua "mod .. \" + LEFT\"") "hl.dsp.focus({ direction = \"left\" })" {})
          (bind (lua "mod .. \" + RIGHT\"") "hl.dsp.focus({ direction = \"right\" })" {})
          (bind (lua "mod .. \" + UP\"") "hl.dsp.focus({ direction = \"up\" })" {})
          (bind (lua "mod .. \" + DOWN\"") "hl.dsp.focus({ direction = \"down\" })" {})
          (bind (lua "mod .. \" + J\"") "hl.dsp.layout(\"togglesplit\")" {})
          (bind (lua "mod .. \" + ALT + LEFT\"") "hl.dsp.window.move({ direction = \"left\" })" {})
          (bind (lua "mod .. \" + ALT + RIGHT\"") "hl.dsp.window.move({ direction = \"right\" })" {})
          (bind (lua "mod .. \" + ALT + UP\"") "hl.dsp.window.move({ direction = \"up\" })" {})
          (bind (lua "mod .. \" + ALT + DOWN\"") "hl.dsp.window.move({ direction = \"down\" })" {})

          # Workspaces
          (bind (lua "mod .. \" + S\"") "hl.dsp.workspace.toggle_special(\"magic\")" {})
          (bind (lua "mod .. \" + SHIFT + S\"") "hl.dsp.window.move({ workspace = \"special:magic\" })" {})
          (bind (lua "mod .. \" + mouse_down\"") "hl.dsp.focus({ workspace = \"e+1\" })" {})
          (bind (lua "mod .. \" + mouse_up\"") "hl.dsp.focus({ workspace = \"e-1\" })" {})

          # Applications
          (bind (lua "mod .. \" + E\"") "hl.dsp.exec_cmd(\"nautilus\")" {})

          # QuickShell modules
          (commandBind (lua "mod .. \" + SPACE\"") "qs ipc call launcher toggle" {})
          (commandBind (lua "mod .. \" + SHIFT + W\"") "qs ipc call wallpaper toggle" {})
          (commandBind (lua "mod .. \" + SHIFT + E\"") "qs ipc call emoji toggle" {})
          (commandBind (lua "mod .. \" + V\"") "qs ipc call clipboard toggle" {})
          (commandBind (lua "mod .. \" + P\"") "qs ipc call powermenu toggle" {})
          (commandBind (lua "mod .. \" + ALT + L\"") "qs ipc call lockscreen toggle" {})
          (commandBind (lua "mod .. \" + D\"") "qs ipc call dashboard toggle" {})
          (commandBind (lua "mod .. \" + N\"") "qs ipc call notifCenter toggle" {})
          (commandBind (lua "mod .. \" + C\"") "qs ipc call controlCenter toggle" {})
          (commandBind (lua "mod .. \" + B\"") "qs ipc call battery toggle" {})

          # Mouse controls
          (bind (lua "mod .. \" + mouse:272\"") "hl.dsp.window.drag()" {mouse = true;})
          (bind (lua "mod .. \" + mouse:273\"") "hl.dsp.window.resize()" {mouse = true;})

          # Power and hardware keys
          (bind "XF86PowerOff" powerToggle locked)
          (commandBind "XF86AudioRaiseVolume" "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+" (repeating // locked))
          (commandBind "XF86AudioLowerVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-" (repeating // locked))
          (commandBind "XF86AudioMute" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" repeating)
          (commandBind "XF86AudioMicMute" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle" repeating)
          (commandBind "XF86MonBrightnessUp" "brightnessctl -e4 -n2 set 2%+" (repeating // locked))
          (commandBind "XF86MonBrightnessDown" "brightnessctl -e4 -n2 set 2%-" (repeating // locked))

          # Screenshots
          (commandBind "Print" "~/.config/quickshell/scripts/screenshot.sh full" locked)
          (commandBind "SHIFT + Print" "~/.config/quickshell/scripts/screenshot.sh region" locked)
          (commandBind "ALT + Print" "~/.config/quickshell/scripts/screenshot.sh window" {})

          # Media playback
          (commandBind "XF86AudioPlay" "playerctl play-pause" locked)
          (commandBind "XF86AudioPause" "playerctl play-pause" locked)
          (commandBind "XF86AudioNext" "playerctl next" locked)
          (commandBind "XF86AudioPrev" "playerctl previous" locked)
        ]
        ++ workspaceBinds;
    };
  };

  services.hyprpolkitagent.enable = true;
}
