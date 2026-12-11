# HM prefs for probook (placeholder). Own file so it can diverge from other hosts.
# Shared shell/git/editors come from everyComputer.
{
  flake.modules.nixos."host-probook-setup" = {
    home-manager.users.John = {
      # DE / machine prefs go here later.
    };
  };
}
