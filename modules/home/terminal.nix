# ─────────────────────────────────────────────────────────────────────
# Shell: zsh + plugins, aliases, and the oh-my-posh prompt.
# ─────────────────────────────────────────────────────────────────────
{ lib, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;          # grey suggestions from history
    historySubstringSearch.enable = true;  # type part of a command, press ↑
    fastSyntaxHighlighting.enable = true;

    plugins = [
      {
        name = "fzf-tab"; # fuzzy menu for Tab completion
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];

    shellAliases = {
      # NixOS
      nix-update = "nh os switch";                       # rebuild & switch this machine
      refresh-flake-lock = "nix flake update --flake /etc/nixos";

      # git
      gi = "git init";
      gr = "git remote add origin";
      ga = "git add";
      gc = "git commit -m";
      gps = "git push origin main";
      gpl = "git pull origin main";

      # devenv
      di = "devenv init";
      ds = "devenv shell";
      du = "devenv up";
      dd = "devenv down";

      # uv (Python)
      ui = "uv init --bare";
      ur = "uv run python";
      ua = "uv add";
      um = "uv remove";
      us = "uv sync";
      ut = "uv tree";

      c = "clear";
      e = "exit";
    };

    initContent = ''
      # devenv is a heavy app, so it may not be installed yet (lite install).
      if command -v devenv >/dev/null; then
        eval "$(devenv hook zsh)"
      fi

      if [[ "$TERM_PROGRAM" == ghostty ]]; then
        fastfetch
      fi

      unsetopt nomatch

      # Ctrl+←/→ jump words, Ctrl+Backspace/Delete delete words, Home/End.
      bindkey '^[[1;5C' forward-word
      bindkey '^[[1;5D' backward-word
      bindkey '^H' backward-kill-word
      bindkey '^[[3;5~' kill-word
      bindkey '^[[H' beginning-of-line
      bindkey '^[[F' end-of-line
    '';
  };

  programs.oh-my-posh = {
    enable = true;
    enableZshIntegration = true;
    settings = lib.importJSON ./zsh-themes/amro-theme.json;
  };
}
