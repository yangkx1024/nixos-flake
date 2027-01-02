{
  config,
  lib,
  pkgs,
  ...
}: let
  # Rendered by Pollen's community "bat" template (modules/home/pollen.nix).
  themeFile = "${config.xdg.configHome}/bat/themes/pollen-theme.tmTheme";
in {
  programs.bat = {
    enable = true;
    config = {
      pager = "less -FR";
      # other styles available and cane be combined
      #  style = "numbers,changes,headers,rule,grid";
      style = "full";
      theme = "pollen-theme";
    };
    extraPackages = with pkgs.bat-extras; [
      batman
      batpipe
      batgrep
    ];
  };
  home.sessionVariables = {
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
    MANROFFOPT = "-c";
  };

  # bat only sees themes that are compiled into its cache, so every palette
  # change needs a `bat cache --build`, which the template leaves to the user.
  # Watch the rendered theme.
  systemd.user.paths.bat-pollen-theme = {
    Unit.Description = "Watch Pollen's bat theme";
    Path.PathChanged = themeFile;
    Install.WantedBy = ["default.target"];
  };
  systemd.user.services.bat-pollen-theme = {
    Unit.Description = "Rebuild bat cache after Pollen renders its theme";
    Service = {
      Type = "oneshot";
      # Same workaround as home-manager's batCache activation:
      # https://github.com/sharkdp/bat/issues/1726
      WorkingDirectory = "${pkgs.emptyDirectory}";
      ExecStart = "${lib.getExe config.programs.bat.package} cache --build";
    };
  };
}
