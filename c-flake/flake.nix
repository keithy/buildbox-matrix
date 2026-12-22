{
  description = "hello, in C, built hermetically";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "hello-c";
        version = "0.1.0";

        src = ./.;

        buildPhase = ''
          mkdir -p build
          cc -O2 -Wall -Wextra -c -o build/main.o src/main.c
          cc -O2 -Wall -Wextra -c -o build/greeting.o src/greeting.c
          cc -O2 -o hello-c build/main.o build/greeting.o
        '';

        installPhase = ''
          mkdir -p $out/bin
          cp hello-c $out/bin/
        '';
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.gcc ];
      };
    };
}
