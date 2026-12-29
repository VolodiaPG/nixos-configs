# My variables. Every module gets them as `flake.config.me`.
#
# This repository is public. A host can replace any of them in
# ~/.config/nixos-configs/local.nix, for example the ones that name an employer.
# See "Variables" in README.md.
let
  # Nix reads this file only with `--impure`, which `just home` passes. Without
  # it, HOME is empty.
  home = builtins.getEnv "HOME";
  localFile = "${home}/.config/nixos-configs/local.nix";
  local = if home != "" && builtins.pathExists localFile then import localFile else { };
in
{
  me = {
    name = "Volodia P.G.";
    username = "volodia";
    cachixName = "volodiapg";
    homeDirectory = stdenv: if stdenv.hostPlatform.isDarwin then "/Users/volodia" else "/home/volodia";
    email = "volodia.parol-guarino@proton.me";
    # The key in ~/.ssh, for SSH and to sign Git commits.
    sshKey = "id_ed25519";
    # For example:
    #   proxy = {
    #     url = "http://proxy.example:3128";
    #     noProxy = [ "localhost" "127.0.0.1" ".example" ];
    #   };
    proxy = null;
    keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCpDmkY5OctLdxrPUcnRafndhDvvgw/GNYvgo4I9LrPJ341vGzwgqSi90YRvn725DkYHmEi1bN7i3W2x1AQbuvEBzxMG3BlwtEGtz+/5rIMY+5LRzB4ppN+Ju/ySbPKSD2XpVgVOCegc7ZtZ4XpAevVsi/kyg35RPNGmljEyuN1wIxBVARZXZezsGf1MHzxEqiNogeAEncPCk/P44B6xBRt9qSxshIT/23Cq3M/CpFyvbI0vtdLaVFIPox6ACwlmTgdReC7p05EefKEXaxVe61yhBquzRwLZWf6Y8VESLFFPZ+lEF0Shffk15k97zJICVUmNPF0Wfx1Fn5tQyDeGe2nA5d2aAxHqvl2mJk/fccljzi5K6j6nWNf16pcjWjPqCCOTs8oTo1f7gVXQFCzslPnuPIVUbJItE3Ui+mSTv9KF/Q9oH02FF40mSuKtq5WmntV0kACfokRJLZ6slLabo0LgVzGoixdiGwsuJbWAsNNHURoi3lYb8fMOxZ/2o4GZik= volodia@volodia-msi"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH7eU7+cUxzOuU3lfwKODvOvCVa6PM635CwP66Qv05RT volodia.parol-guarino@proton.me"
    ];
    extra-substituters = [
      "https://cache.nixos.org?priority=10"
      "https://nix-community.cachix.org?priority=15"
      "https://volodiapg.cachix.org?priority=30"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "volodiapg.cachix.org-1:XcJQeUW+7kWbHEqwzFbwIJ/fLix3mddEYa/kw8XXoRI="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    hetzner-user = "u593939";
  }
  // local;
}
