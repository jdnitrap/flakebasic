# Shared HM git + gh (tokens stay in the OS keyring).
{
  flake.modules.nixos."home-git" =
  { pkgs, lib, ... }:

  {
    home-manager.users.John = { pkgs, config, lib, ... }: {
      programs.git = {
        enable = true;
        lfs.enable = true;
        settings = {
          user.name = "John";
          user.email = "jdnitrap@gmail.com";
          init.defaultBranch = "main";
          pull.rebase = true;
          safe.directory = "/home/John/github-projects";
        };
      };

      programs.gh = {
        enable = true;
        settings = {
          git_protocol = "https";
          prompt = "enabled";
          editor = "micro";
        };
        gitCredentialHelper.enable = true;
      };
    };
  }
;
}
