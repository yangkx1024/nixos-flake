{...}: {
  hardware = {
    graphics.enable = true;
    enableRedistributableFirmware = true;
    i2c.enable = true; # DDC/CI for monitor control via ddcutil
    keyboard.qmk.enable = true;
    bluetooth.enable = true;
    bluetooth.powerOnBoot = true;
  };
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", KERNEL=="usb[0-9]*", KERNELS=="0000:c5:00.3", ATTR{power/wakeup}="enabled"
  '';
  local.hardware-clock.enable = false;
}
