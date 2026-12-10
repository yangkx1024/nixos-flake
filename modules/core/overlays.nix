{inputs, ...}: {
  nixpkgs.overlays = [
    # Provide package overlay here
    inputs.msime.overlays.default
  ];
}
