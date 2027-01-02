{
  config,
  lib,
  pkgs,
  ...
}: let
  # Papirus-Dark / Papirus-Light, rendered by Pollen per mode. Not plain
  # Papirus for light: it pairs dark app icons with light panel/tray icons,
  # which wash out on a light bar.
  iconTheme = "Papirus-{{ mode | pascal_case }}";

  applyModeTheme = pkgs.writeShellApplication {
    name = "pollen-mode-theme";
    runtimeInputs = [pkgs.coreutils pkgs.dconf];
    text = ''
      icons=$1 qtct_dir=$2 mode=$3

      # Skip no-op writes: every write makes running GTK apps reload.
      set_key() {
        if [ "$(dconf read "$1")" != "'$2'" ]; then
          dconf write "$1" "'$2'"
        fi
      }

      # GTK3, GTK4 (via the portal) and Pollen's own launcher/tray icons all
      # resolve through this key.
      set_key /org/gnome/desktop/interface/icon-theme "$icons"

      # GTK3 has no colour-scheme of its own; Pollen's theme.gtk_theme is one
      # fixed name, so pick the adw-gtk3 variant here.
      case $mode in
        dark) set_key /org/gnome/desktop/interface/gtk-theme adw-gtk3-dark ;;
        *) set_key /org/gnome/desktop/interface/gtk-theme adw-gtk3 ;;
      esac

      # Pollen rewrites the conf in place, but qt5ct/qt6ct only watch their
      # directory for added/removed entries, so make one to reload running apps.
      touch "$qtct_dir/.reload"
      rm -f "$qtct_dir/.reload"
    '';
  };
in {
  # The icon theme follows Pollen's light/dark mode, so Pollen owns it, not
  # Home Manager (gtk.nix explains why gtk.iconTheme stays unset). qt5ct/qt6ct
  # read icon_theme from their one config file, so that file is a Pollen user
  # template rather than a fixed xdg.configFile. Templates render at startup and
  # on every mode switch, and post_hook gets the same {{ mode }}.
  programs.pollen.settings.theme.templates.user =
    {
      # Pollen's own qt template is a KColorScheme; qtct takes this format,
      # which Noctalia's template already has.
      qtct-colors = {
        input_path = "${config.programs.noctalia.package}/share/noctalia/assets/templates/qt/qtct.conf";
        output_path = map (qtct: "${config.xdg.configHome}/${qtct}/colors/pollen-theme.conf") ["qt5ct" "qt6ct"];
      };
    }
    // lib.mapAttrs (qtct: fonts: let
      dir = "${config.xdg.configHome}/${qtct}";
    in {
      input_path = "${pkgs.writeText "${qtct}.conf" ''
        [Appearance]
        color_scheme_path=${dir}/colors/pollen-theme.conf
        custom_palette=true
        icon_theme=${iconTheme}

        [Fonts]
        ${fonts}''}";
      output_path = "${dir}/${qtct}.conf";
      post_hook = "${lib.getExe applyModeTheme} ${iconTheme} ${dir} {{ mode }}";
      # Both entries drive the same dconf key; don't let them overlap.
      hook_async = false;
    }) {
      # The two tools serialise fonts differently.
      qt5ct = ''
        fixed="Maple Mono NF CN,10,-1,5,50,0,0,0,0,0,Regular"
        general="Noto Sans,10,-1,5,50,0,0,0,0,0"
      '';
      qt6ct = ''
        fixed="Maple Mono NF CN,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,Regular"
        general="Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
      '';
    };
}
