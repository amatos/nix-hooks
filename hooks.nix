# The shared hook set, in git-hooks.nix's `hooks` format. Every option is
# documented at https://github.com/cachix/git-hooks.nix (modules/hooks.nix).
{
  # Nix
  nixfmt.enable = true; # RFC 166 formatting
  statix.enable = true; # anti-patterns; reads statix.toml from the repo root
  deadnix.enable = true; # unused bindings and arguments

  # Markdown
  markdownlint = {
    enable = true;
    settings.configuration = {
      # Line length and table pipe alignment are formatting preferences, not
      # errors.
      MD013 = false;
      MD060 = false;
    };
  };

  # File hygiene
  check-merge-conflicts.enable = true;
  check-added-large-files.enable = true;
  check-case-conflicts.enable = true;
  check-yaml.enable = true;
  end-of-file-fixer.enable = true;
  trim-trailing-whitespace.enable = true;

  # Secrets in staged changes
  gitleaks.enable = true;

  # Commit messages follow Conventional Commits (commit-msg stage)
  convco.enable = true;
}
