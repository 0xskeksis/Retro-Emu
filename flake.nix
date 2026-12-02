{
  description = "RetroEmu";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    crane.url = "github:ipetkov/crane";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    crane,
    rust-overlay,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs {
        inherit system;
        overlays = [(import rust-overlay)];
      };

      rustToolchain = pkgs.rust-bin.stable.latest.default;
      craneLib = (crane.mkLib pkgs).overrideToolchain rustToolchain;

      src = craneLib.cleanCargoSource ./.;

      commonArgs = {
        inherit src;
        strictDeps = true;
        pname = "retroemu";
        version = "0.1.0";
        nativeBuildInputs = [pkgs.pkg-config];
        buildInputs = [pkgs.SDL2];
        cargoExtraArgs = "--no-default-features";
      };

      cargoArtifacts = craneLib.buildDepsOnly commonArgs;

      retroemu = craneLib.buildPackage (commonArgs // {inherit cargoArtifacts;});
    in {
      packages = {
        default = retroemu;
        inherit retroemu;
      };

      checks = {
        inherit retroemu;

        retroemu-clippy = craneLib.cargoClippy (commonArgs
          // {
            inherit cargoArtifacts;
            cargoClippyExtraArgs = "--all-targets";
          });

        retroemu-tests = craneLib.cargoTest (commonArgs // {inherit cargoArtifacts;});
      };

      devShells.default = craneLib.devShell {
        packages = [
          rustToolchain
          pkgs.rust-analyzer
          pkgs.SDL2
          pkgs.pkg-config
          pkgs.cmake
        ];
      };

      formatter = pkgs.alejandra;
    });
}
