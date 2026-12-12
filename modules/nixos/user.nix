# ─────────────────────────────────────────────────────────────────────
# Your user account and home-manager.
#
# Each machine picks its own home config in hosts/<machine>/default.nix:
#   home-manager.users.copa = import ./home.nix;
# ─────────────────────────────────────────────────────────────────────
{ inputs, pkgs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  programs.zsh.enable = true; # must be on system-wide to be a login shell

  users.users.copa = {
    isNormalUser = true;
    extraGroups = [
      "wheel"           # can use sudo
      "networkmanager"  # can change Wi-Fi without sudo
      "docker"          # can run docker without sudo
    ];
    shell = pkgs.zsh;
    # Password is set with `passwd copa`, not here.
  };

  home-manager = {
    useGlobalPkgs = true;     # use the system's nixpkgs (and allowUnfree)
    useUserPackages = true;   # install home.packages into the user profile
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "backup"; # existing files get renamed to *.backup
  };
}
