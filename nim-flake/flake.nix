{
  description = "hello, in Nim, built hermetically";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "hello-nim";
        version = "0.1.0";

        src = ./.;

        buildPhase = ''
          nim c -d:release --nimcache:build -o:hello_nim hello_nim.nim
        '';

        # Nim writes its cache to $HOME, and the build sandbox has no
        # writable home. It is set on the derivation, so that it is in
        # the environment of every phase.
        HOME = "/tmp";

        installPhase = ''
          mkdir -p $out/bin
          cp hello_nim $out/bin/
        '';

        nativeBuildInputs = [ pkgs.nim ];
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.nim pkgs.nimble ];
      };
    };
}
