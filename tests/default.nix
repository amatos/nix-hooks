# Checks for the shared hook set: it passes this repo and a clean fixture, a
# consumer can turn a hook off, and each failing fixture is rejected.
{ pkgs, self }:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  run = src: self.lib.mkHooks { inherit system src; };
  rejects = name: pkgs.testers.testBuildFailure (run ./fixtures/${name});
in
{
  # This repo, with the hooks it ships. The fixtures fail on purpose, so no
  # hook checks them; the dev shell installs this same configuration.
  self = self.lib.mkHooks {
    inherit system;
    src = ../.;
    excludes = [ "^tests/fixtures/" ];
  };

  clean = run ./fixtures/clean;

  override = self.lib.mkHooks {
    inherit system;
    src = ./fixtures/unformatted;
    hooks.nixfmt.enable = false;
  };

  unformatted = rejects "unformatted";
  dead-code = rejects "dead-code";
  invalid-yaml = rejects "invalid-yaml";
}
