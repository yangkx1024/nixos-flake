{
  inputs,
  pkgs,
  ...
}: let
  pollen = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};
in {
  imports = [inputs.pollen.nixosModules.pollen-login];

  # Login screen for every Wayland session. Its look comes from Settings →
  # Power & Security → Login Screen → Match desktop appearance, not from here.
  services.displayManager.pollen-login.enable = true;

  # The Pollen session; Hyprland + Noctalia stays beside it. Its desktop
  # needs the Umbriel and toolkit of the same release, hence Pollen's
  # compositor and portal in place of nixpkgs'. Luciole is in
  # modules/home/luciole.nix.
  programs.umbriel = {
    package = pollen.umbriel;
    portalPackage = pollen.xdg-desktop-portal-umbriel;
  };

  environment.systemPackages = [
    pollen.pollen-session
    pollen.pollen-desktop
    pollen.pollen-settings
    pollen.pollen-greeter
    pollen.pollen-calc
  ];

  services.displayManager.sessionPackages = [pollen.pollen-session];
  systemd.packages = [pollen.pollen-session];

  # XDG_CURRENT_DESKTOP is pollen:umbriel, and /etc/xdg is searched before
  # the session package's pollen-portals.conf, so without this file the
  # session would pick up umbriel-portals.conf (modules/core/umbriel.nix).
  # The package's routes, plus Background as there.
  xdg.portal = {
    extraPortals = [pollen.pollen-desktop pollen.luciole];
    config.pollen = {
      default = ["umbriel" "gtk"];
      "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      "org.freedesktop.impl.portal.Settings" = ["gtk" "pollen"];
      "org.freedesktop.impl.portal.Background" = "gnome";
    };
  };
}
