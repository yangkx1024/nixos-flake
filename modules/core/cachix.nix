{lib, ...}: {
  # cache.nixos.org and its key are already added by the NixOS nix module; a
  # second spelling ("…org" vs "…org/") would count as a separate substituter.
  nix.settings = {
    substituters = lib.mkAfter [
      "https://cache.numtide.com"
      "https://nix-community.cachix.org"
      "https://yangkx.cachix.org"
    ];
    trusted-public-keys = lib.mkAfter [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "yangkx.cachix.org-1:Pj7xCU2U9D/4cahR+7K/ILyGgpITtMINuvDxd3dUNQc="
    ];
  };
}
