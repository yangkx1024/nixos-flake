{inputs, ...}: {
  # Rex, the multiplexer for all work. https://www.superlogical.com/rex
  imports = [inputs.rex.homeManagerModules.default];

  programs.rex.enable = true;

  # Reached as https://nixos.<tailnet>.ts.net through the host tailscaled's Serve,
  # set once with: tailscale serve --bg --https=7297 unix:/run/user/1000/rex/serve.sock
  services.rex = {
    enable = true;
    extraListen = ["tailnet-serve:///run/user/1000/rex/serve.sock"];
  };
}
