{
  description = "Shared pre-commit hooks for Nix flakes, built on git-hooks.nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      git-hooks,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # The shared hook set, as git-hooks.nix `hooks` settings.
      hooks = import ./hooks.nix;

      # mkHooks { system, src, hooks ? { }, excludes ? [ ] }
      #
      # Runs git-hooks.nix with the shared hook set. `hooks` is merged over the
      # shared set, so a repo can add a hook, change one's settings, or turn one
      # off (`markdownlint.enable = false;`). `excludes` lists regexes of paths
      # that no hook checks. Returns git-hooks.nix's result:
      # `shellHook` installs the hooks in a dev shell, `enabledPackages` lists
      # their tools, and the result itself is a check that runs every hook on
      # every file.
      #
      # Hook tools come from this flake's nixpkgs input: make it follow the
      # consumer's (`inputs.nix-hooks.inputs.nixpkgs.follows = "nixpkgs";`).
      lib.mkHooks =
        {
          system,
          src,
          hooks ? { },
          excludes ? [ ],
        }:
        git-hooks.lib.${system}.run {
          inherit src excludes;
          hooks = lib.recursiveUpdate self.hooks hooks;
        };

      checks = forAllSystems (pkgs: import ./tests { inherit pkgs self; });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          inherit (self.checks.${pkgs.stdenv.hostPlatform.system}.self) shellHook;
          packages = self.checks.${pkgs.stdenv.hostPlatform.system}.self.enabledPackages;
        };
      });

      # The fixtures are malformed on purpose
      formatter = forAllSystems (
        pkgs: pkgs.nixfmt-tree.override { settings.global.excludes = [ "tests/fixtures/*" ]; }
      );
    };
}
