{
  config,
  pkgs,
  ...
}: {
  # Session next to Hyprland; noctalia-greeter's session picker lists both
  # and remembers the last one.
  programs.umbriel.enable = true;

  # Neither umbriel's portal nor gtk implements Background, so autostart and
  # background-permission requests fail; take it from the GNOME portal. This
  # file replaces the portal package's umbriel-portals.conf rather than
  # merging with it, so its two routes are repeated here.
  xdg.portal = {
    extraPortals = [pkgs.xdg-desktop-portal-gnome];
    config.umbriel = {
      default = ["umbriel" "gtk"];
      "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      "org.freedesktop.impl.portal.Background" = "gnome";
    };
  };

  # Fails the build when the portal package routes something this file no
  # longer repeats, e.g. after upstream changes its umbriel-portals.conf.
  system.extraDependencies = [
    (pkgs.runCommandLocal "umbriel-portals-check" {
        upstream = "${config.programs.umbriel.portalPackage}/share/xdg-desktop-portal/umbriel-portals.conf";
        ours = config.environment.etc."xdg/xdg-desktop-portal/umbriel-portals.conf".source;
      } ''
        routes=$(grep -E '^[^#[[:space:]][^=]*=' "$upstream")
        missing=0
        while IFS= read -r line; do
          if ! grep -qxF "$line" "$ours"; then
            echo "umbriel-portals.conf: route missing from xdg.portal.config.umbriel: $line" >&2
            missing=1
          fi
        done <<< "$routes"
        [ "$missing" = 0 ]
        touch $out
      '')
  ];

  # libgxdp only brings up its Wayland connection when GDK_BACKEND is unset or
  # exactly "wayland"; the session's "wayland,x11" (modules/home/session-env.nix)
  # drops the GNOME portal to "exposing settings only", without Background.
  # enableDefaultPath would also pin PATH to coreutils & co. in the override,
  # hiding the session PATH the portal inherits today.
  systemd.user.services.xdg-desktop-portal-gnome = {
    environment.GDK_BACKEND = "wayland";
    enableDefaultPath = false;
  };
}
