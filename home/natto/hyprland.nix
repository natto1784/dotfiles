{
  pkgs,
  inputs,
  config,
  lib,
  conf,
  ...
}:
let
  lua = lib.generators.mkLuaInline;

  mainMod = "SUPER";
  playerctl = "playerctl -p 'playerctld,%any'";

  bind = keys: dispatcher: opts: {
    _args = [
      keys
      (lua dispatcher)
    ]
    ++ lib.optional (opts != { }) opts;
  };

  exec = cmd: ''hl.dsp.exec_cmd("${cmd}")'';

  dirs = [
    {
      d = "left";
      x = -1;
      y = 0;
      keys = [
        "left"
        "H"
      ];
    }
    {
      d = "right";
      x = 1;
      y = 0;
      keys = [
        "right"
        "L"
      ];
    }
    {
      d = "up";
      x = 0;
      y = -1;
      keys = [
        "up"
        "K"
      ];
    }
    {
      d = "down";
      x = 0;
      y = 1;
      keys = [
        "down"
        "J"
      ];
    }
  ];
  forDirs = f: lib.concatMap ({ keys, ... }@dir: map (k: f dir k) keys) dirs;

  startCmds = [
    (with config.home.pointerCursor; "hyprctl setcursor ${name} ${toString size}")
  ]
  ++ (with config.programs; lib.optional eww.enable "${eww.package}/bin/eww open bar");

  toRgba = c: "rgba(${builtins.substring 2 6 c}${builtins.substring 0 2 c})";
in
{
  home.shellAliases.hyprland = "start-hyprland";

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage =
      inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;

    xwayland.enable = true;

    settings = {
      monitor = {
        output = "";
        mode = "highrr";
        position = "auto";
        scale = 1;
      };

      config = {
        input = {
          kb_layout = "us,us";
          kb_variant = "colemak_dh";
          kb_model = "";
          kb_options = "grp:rctrl_toggle";
          kb_rules = "";
          repeat_delay = 300;
          accel_profile = "flat";
          follow_mouse = 1;

          touchpad = {
            natural_scroll = true;
            scroll_factor = 0.4;
          };
        };

        general = with conf.colors.argb { a = "ee"; }; {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 2;
          layout = "dwindle";
          col = {
            active_border = {
              colors = [
                (toRgba mauve)
                (toRgba flamingo)
              ];
              angle = 135;
            };
            inactive_border = toRgba surface0;
          };
        };

        decoration = {
          rounding = 1;
          inactive_opacity = 0.9;

          shadow.enabled = true;

          blur = {
            enabled = true;
            size = 8;
            new_optimizations = true;
            xray = true;
          };
        };

        animations.enabled = true;

        cursor.no_hardware_cursors = 1;

        dwindle.preserve_split = true;

        misc.disable_hyprland_logo = true;
      };

      animation = [
        {
          leaf = "windows";
          enabled = true;
          speed = 3;
          bezier = "default";
          style = "popin 50%";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 3;
          bezier = "default";
          style = "popin 50%";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 3;
          bezier = "default";
        }
        {
          leaf = "fade";
          enabled = true;
          speed = 3;
          bezier = "default";
        }
      ];

      # exec-once
      on = [
        {
          _args = [
            "hyprland.start"
            (lua ''
              function()
                ${lib.concatMapStringsSep "\n  " (c: ''hl.exec_cmd("${c}")'') startCmds}
              end'')
          ];
        }
      ];

      bind = [
        # Hyprland operations
        (bind "${mainMod} + ALT + F" "hl.dsp.exit()" { })
        (bind "${mainMod} + SHIFT + T" "hl.dsp.window.pseudo()" { })
        (bind "${mainMod} + F" ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'' { })
        (bind "${mainMod} + T" ''hl.dsp.window.float({ action = "toggle" })'' { })
        (bind "${mainMod} + SHIFT + Q" "hl.dsp.window.close()" { })
        (bind "${mainMod} + SHIFT + comma" ''hl.dsp.focus({ monitor = "-1" })'' { })
        (bind "${mainMod} + SHIFT + period" ''hl.dsp.focus({ monitor = "+1" })'' { })

        # Launchers
        (bind "${mainMod} + RETURN" (exec "foot") { })
        # hyprctl dispatch exec is hyprlang-era; use tofi's own launch / a detached sh instead
        (bind "${mainMod} + D" (exec "pkill tofi || tofi-drun --drun-launch=true") { })
        (bind "${mainMod} + SHIFT + D" (exec "pkill tofi || tofi-run --require-match=false | setsid -f sh")
          { }
        )

        # Media
        (bind "XF86AudioRaiseVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+") { })
        (bind "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") { })
        (bind "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") { })

        # Backlight
        (bind "XF86MonBrightnessUp" (exec "light -A 5") { })
        (bind "XF86MonBrightnessDown" (exec "light -U 5") { })

        # XWayland keymaps
        (bind "${mainMod} + SHIFT + F1" (exec "setxkbmap us colemak_dh") { })
        (bind "${mainMod} + SHIFT + F2" (exec "setxkbmap us basic") { })

        # Screenshot
        (bind "PRINT" (exec "grimblast --notify copysave screen") { })
        (bind "SHIFT + PRINT" (exec "grimblast --notify copysave area") { })

        # Playerctl
        (bind "${mainMod} + P" (exec "${playerctl} play-pause") { })
        (bind "XF86AudioPlay" (exec "${playerctl} play-pause") { })
        (bind "XF86AudioNext" (exec "${playerctl} position 5+") { })
        (bind "XF86AudioPrev" (exec "${playerctl} position 5-") { })
        (bind "${mainMod} + XF86AudioNext" (exec "${playerctl} next") { })
        (bind "${mainMod} + XF86AudioPrev" (exec "${playerctl} previous") { })

        # Mouse
        (bind "${mainMod} + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
        (bind "${mainMod} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })
        (bind "${mainMod} + ALT + mouse:272" "hl.dsp.window.resize()" { mouse = true; })
      ]
      # Focus (arrows + hjkl)
      ++ forDirs ({ d, ... }: k: bind "${mainMod} + ${k}" ''hl.dsp.focus({ direction = "${d}" })'' { })
      # Move window (old binde -> repeating)
      ++ forDirs (
        { d, ... }:
        k:
        bind "${mainMod} + SHIFT + ${k}" ''hl.dsp.window.move({ direction = "${d}" })'' {
          repeating = true;
        }
      )
      # Resize (old binde -> repeating)
      ++ forDirs (
        { x, y, ... }:
        k:
        bind "SHIFT + ALT + ${k}"
          "hl.dsp.window.resize({ x = ${toString (10 * x)}, y = ${toString (10 * y)}, relative = true })"
          { repeating = true; }
      )
      # Workspaces 1-10
      ++ lib.concatMap (
        i:
        let
          key = toString (lib.mod i 10);
        in
        [
          (bind "${mainMod} + ${key}" "hl.dsp.focus({ workspace = ${toString i} })" { })
          (bind "${mainMod} + SHIFT + ${key}"
            "hl.dsp.window.move({ workspace = ${toString i}, follow = false })"
            { }
          )
        ]
      ) (lib.range 1 10);
    };
  };
}
