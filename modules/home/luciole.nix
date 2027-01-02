{
  inputs,
  pkgs,
  ...
}: {
  home.packages = [inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system}.luciole];
}
