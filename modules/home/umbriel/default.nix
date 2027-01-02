{
  inputs,
  osConfig,
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.umbriel;
in {
  imports = [
    inputs.umbriel.homeModules.default
    ./binds.nix
    ./config.nix
    ./rules.nix
  ];

  # settings is an attrset merged from the files above. The package is the
  # NixOS module's (modules/core/pollen.nix).
  programs.umbriel = {
    enable = true;
    inherit (osConfig.programs.umbriel) package;
  };

  # The flake dropped build-time validation, and at startup any config error
  # makes Umbriel fall back to its default config. `config validate` fails on
  # any warning, including unknown actions and bad regexes.
  home.extraDependencies = let
    configFile = config.xdg.configFile."umbriel/config.toml".source;
  in [
    (pkgs.runCommandLocal "umbriel-config-check" {} ''
      ${lib.getExe cfg.package} config validate -c ${configFile}
      touch $out
    '')
  ];
}
