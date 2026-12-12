# ─────────────────────────────────────────────────────────────────────
# git + an SSH key for GitHub.
#
# On first activation an SSH key is created at ~/.ssh/id_ed25519_github.
# Add it to GitHub:  cat ~/.ssh/id_ed25519_github.pub
#   → github.com → Settings → SSH and GPG keys → New SSH key
# ─────────────────────────────────────────────────────────────────────
{ lib, pkgs, ... }:

{
  # Runs on every switch, but only creates the key if it's missing.
  home.activation.githubkey = lib.hm.dag.entryAfter ["writeBoundary"] ''
    key="$HOME/.ssh/id_ed25519_github"

    # Remove a broken (empty) key left by an interrupted run.
    if [ -f "$key" ] && [ ! -s "$key" ]; then
      rm -f "$key" "$key.pub"
    fi

    if [ ! -f "$key" ]; then
      mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
      ${pkgs.openssh}/bin/ssh-keygen -t ed25519 -N "" -C "feelingjeez@gmail.com" -f "$key"
    fi
  '';

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      identityFile = "~/.ssh/id_ed25519_github";
      identitiesOnly = true;
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.email = "feelingjeez@gmail.com";
      user.name = "sora-yuka";
      init.defaultBranch = "main";
    };
  };
}
