{
  description = "hello, in Go, built hermetically";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "hello-go";
        version = "0.1.0";

        src = ./.;

        buildPhase = ''
          mkdir -p build
          go build -o build/hello-go .
        '';

        # Go's build cache lives in $HOME, and the build sandbox has
        # no writable home: "failed to initialize build cache at
        # /homeless-shelter/.cache/go-build: permission denied".
        #
        # They are set on the derivation rather than in a phase, so
        # that they are in the environment of every phase: a phase
        # that exports them does not reach the others.
        HOME = "/tmp";
        GOCACHE = "/tmp/go-build";
        GOPATH = "/tmp/go-path";
        GOFLAGS = "-mod=mod";

        installPhase = ''
          mkdir -p $out/bin
          cp build/hello-go $out/bin/
        '';

        nativeBuildInputs = [ pkgs.go ];
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.go ];
      };
    };
}
