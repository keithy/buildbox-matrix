{
  description = "hello, in Python, built hermetically";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "hello-python";
        version = "0.1.0";

        src = ./.;

        buildPhase = ''
          mkdir -p dist
          # The source's timestamp is normalised to 1970 by Nix, and a
          # zip cannot hold a time before 1980: "ValueError: ZIP does
          # not support timestamps before 1980". So the file is
          # touched before it is put in the wheel.
          touch -d "1980-01-01" hello_python.py
          python3 -m zipfile -c dist/hello_python-0.1.0-py3-none-any.whl hello_python.py
        '';

        installPhase = ''
          mkdir -p $out/lib
          cp dist/hello_python-0.1.0-py3-none-any.whl $out/lib/
        '';

        nativeBuildInputs = [ pkgs.python3 ];
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.python3 ];
      };
    };
}
