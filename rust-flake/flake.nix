{
  description = "hello, in Rust, built hermetically";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.rustPlatform.buildRustPackage {
        pname = "hello-rust";
        version = "0.1.0";

        src = ./.;
        cargoLock.lockFile = ./Cargo.lock;

        buildPhase = ''
          runHook preBuild
          cargo build --release
          runHook postBuild
        '';

        # Cargo keeps its registry in $HOME, and the build sandbox has
        # no writable home. They are set on the derivation, so that
        # they are in the environment of every phase.
        HOME = "/tmp";
        CARGO_HOME = "/tmp/cargo";

        installPhase = ''
          runHook preInstall
          mkdir -p $out/bin
          cp target/release/hello-rust $out/bin/
          runHook postInstall
        '';
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.rustc pkgs.cargo ];
      };
    };
}
