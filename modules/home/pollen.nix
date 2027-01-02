{
  inputs,
  config,
  lib,
  pkgs,
  ...
}: let
  pollen = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};
  home = config.home.homeDirectory;
  tomlFormat = pkgs.formats.toml {};

  sysmon = stat: {
    type = "sysmon";
    inherit stat;
    visualization = "none";
  };

  configFile = tomlFormat.generate "pollen-config.toml" config.programs.pollen.settings;
in {
  # Pollen has no Home Manager module; this stands in for one so other
  # modules can add to the settings (icon-theme.nix).
  options.programs.pollen.settings = lib.mkOption {
    inherit (tomlFormat) type;
    default = {};
    description = "Written to $XDG_CONFIG_HOME/pollen/config.toml.";
  };

  # Port of modules/home/noctalia.nix, which now only serves the Hyprland
  # session. Settings saves its changes in ~/.local/state/pollen/pollen.toml,
  # which wins over this file key by key.
  #
  # Not ported: the usbeehive plugin (Noctalia's plugin API), the lock screen
  # blur and tint, greeter sync, or the shadow direction, which have no
  # counterpart.
  config.programs.pollen.settings = {
    shell = {
      avatar_path = "${config.xdg.configHome}/face.jpg";
      clipboard_auto_paste = "off";
      launch_apps_as_systemd_services = true;
      launcher.default_view = "all";
      # Noctalia's glass panels and 0.8 bar.
      material.background_opacity = 0.8;
      panel = {
        background_opacity = 0.8;
        open_near_click_control_center = true;
      };
    };

    theme = {
      mode = "auto";
      source = "builtin";
      builtin = "Ayu";
      # Each writes a pollen-theme.* file the app's own module points at.
      # gtk also appends its import to gtk-{3,4}.0/gtk.css.
      templates = {
        builtin_ids = ["gtk" "luciole"];
        community_ids = ["bat" "btop" "fzf" "ghostty" "kitty" "lazygit" "neovim" "zed"];
      };
    };

    wallpaper = {
      directory = "${home}/Pictures/Wallpapers";
      transition = ["fade" "disc" "stripes" "wipe" "honeycomb"];
      edge_smoothness = 0.05;
      transition_on_startup = true;
      default.path = "${home}/Pictures/Wallpapers/default.jpg";
    };

    location = {
      auto_locate = true;
      address = "Singapore";
    };

    osd.position = "top_right";

    idle.behavior = {
      lock = {
        enabled = true;
        timeout = 600;
      };
      # Slightly after lock, as in noctalia.nix.
      "screen-off" = {
        enabled = true;
        timeout = 605;
      };
      "lock-and-suspend" = {
        enabled = true;
        timeout = 1800;
      };
    };

    bar = {
      # Noctalia's dock is off.
      bottom.enabled = false;
      default = {
        # Pollen's implicit default bar is dropped once a bar is defined here.
        margin_ends = "5%";
        widget_spacing = 10;
        widget_background.enabled = true;
        start = ["workspaces" "active_window" "media"];
        center = ["clock"];
        end = ["audio_visualizer" "temp" "ram" "disk" "tray" "volume" "notifications" "control-center"];
      };
    };

    plugins.enabled = ["pollen/translator"];

    widget = {
      clock = {
        format = "%Y年%m月%d日 %A %H:%M";
        vertical_format = "%H %M - %m %d";
        tooltip_format = "%Y年%m月%d日 %A %H:%M:%S";
      };
      audio_visualizer.width = 100;
      media.hide_when_no_media = true;
      temp = sysmon "cpu_temp";
      ram = sysmon "ram_pct";
      disk = sysmon "disk_used_pct";
    };

    # Noctalia's control_center.shortcuts, in the default Home column.
    control_center.home_right = [
      "profile"
      "spacer"
      "tile:bluetooth"
      "tile:dark_mode"
      "tile:notification"
      "tile:power_profile"
      "tile:caffeine"
      "tile:recorder"
      "spacer"
      "volume"
      "microphone"
      "brightness"
      "spacer"
      "system"
    ];
  };

  config.xdg.configFile."pollen/config.toml".source = configFile;

  config.home.extraDependencies = [
    (pkgs.runCommandLocal "pollen-config-check" {} ''
      export HOME=$PWD XDG_RUNTIME_DIR=$PWD
      ${lib.getExe' pollen.pollen-desktop "pollen-desktop"} config validate ${configFile} >log 2>&1 || {
        cat log
        exit 1
      }
      cat log
      if grep -q '^warning:' log; then
        exit 1
      fi
      touch $out
    '')
  ];
}
