# LightDM greeter. The host's desktop/WM feature sets defaultSession.
{
  flake.modules.nixos."lightdm" = {
    services.xserver.displayManager.lightdm.enable = true;
  };
}
