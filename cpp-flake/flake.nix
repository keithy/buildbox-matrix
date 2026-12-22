{
  description = "hello, in C++, built hermetically";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "hello-cpp";
        version = "0.1.0";

        src = ./.;

        buildPhase = ''
          mkdir -p build
          c++ -O2 -Wall -Wextra -std=c++17 -c -o build/main.o src/main.cpp
          c++ -O2 -Wall -Wextra -std=c++17 -c -o build/greeting.o src/greeting.cpp
          c++ -O2 -o hello-cpp build/main.o build/greeting.o
        '';

        installPhase = ''
          mkdir -p $out/bin
          cp hello-cpp $out/bin/
        '';
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.stdenv.cc ];
      };
    };
}
