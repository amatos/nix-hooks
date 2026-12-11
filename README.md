# nix-hooks

One pre-commit hook set for my Nix flakes, built on
[git-hooks.nix](https://github.com/cachix/git-hooks.nix).

## Hooks

| Hook | Checks |
| --- | --- |
| nixfmt | Nix formatting (RFC 166) |
| statix | Nix anti-patterns; reads `statix.toml` from the repo root |
| deadnix | unused Nix bindings and arguments |
| markdownlint | Markdown style; line length (MD013) and table alignment (MD060) are off |
| check-merge-conflicts | conflict markers left behind while a merge is in progress |
| check-added-large-files | files over 500 KB |
| check-case-conflicts | names that collide on case-insensitive file systems |
| check-yaml | YAML syntax |
| end-of-file-fixer, trim-trailing-whitespace | whitespace |
| gitleaks | secrets in staged changes |
| convco | Conventional Commits messages (commit-msg) |

The set lives in [hooks.nix](hooks.nix).

## Use it in a flake

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-hooks = {
      url = "github:amatos/nix-hooks";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nix-hooks, self, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
      hooks = nix-hooks.lib.mkHooks {
        inherit system;
        src = self;
      };
    in
    {
      # Runs every hook on every file
      checks.${system}.pre-commit = hooks;

      # Entering the shell installs the hooks into .git/hooks
      devShells.${system}.default = pkgs.mkShellNoCC {
        inherit (hooks) shellHook;
        packages = hooks.enabledPackages;
      };
    };
}
```

Add `.pre-commit-config.yaml` to `.gitignore`: the shell hook links it to a
generated file in the Nix store.

The hook tools come from nix-hooks' `nixpkgs` input, so make it follow yours,
as above.

## Change the set for one repo

`mkHooks` merges `hooks` over the shared set, and `excludes` keeps paths away
from every hook:

```nix
nix-hooks.lib.mkHooks {
  inherit system;
  src = self;
  excludes = [ "^vendor/" ];
  hooks = {
    markdownlint.enable = false;
    deadnix.excludes = [ "_hardware-configuration\\.nix$" ];
    shellcheck.enable = true;
  };
}
```

Any hook or setting from git-hooks.nix works here.

## Develop

```sh
nix develop        # installs this repo's own hooks
nix flake check    # runs the tests in tests/
nix fmt
```

The tests run the hooks on this repo and on the fixtures in `tests/fixtures`:
one that every hook accepts, and one per hook that must reject it.
