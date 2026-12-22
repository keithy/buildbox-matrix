# The build matrix

Twelve builds: six languages, each in its plain form and its flake
form. Each one is built on a disposable cloud host and the artefact
comes home.

The projects are small — a greeting, and something that builds it.
The matrix is about whether the *mechanism* works, not about what it
builds.

This is the test bed for [buildbox](../buildbox), which rents the
host, syncs the tree in and out, builds there, and destroys the host
afterwards.

## The plain form

Each project has a Makefile, so buildbox uses the project's own
mechanism rather than the type's guess.

| project | language | marker | artefact |
|---|---|---|---|
| `c-normal` | C | the `.c` files | `hello-c` |
| `cpp-normal` | C++ | the `.cpp` files | `hello-cpp` |
| `go-normal` | Go | `go.mod` | `hello-go` |
| `rust-normal` | Rust | `Cargo.toml` | `hello-rust` |
| `python-normal` | Python | `pyproject.toml` | a wheel |
| `nim-normal` | Nim | `hello_nim.nimble` | `hello_nim` |

C, C++ and Nim have no manifest, so the source files are the marker.
The compiler comes from the distribution — `build-essential` — and
not from mise, which has no registry entry for one.

## The flake form

The same projects, with a `flake.nix` that builds them hermetically.

| project | how the flake builds it |
|---|---|
| `c-flake` | `pkgs.stdenv.mkDerivation` |
| `cpp-flake` | `pkgs.stdenv.mkDerivation` |
| `go-flake` | `pkgs.stdenv.mkDerivation` with `pkgs.go` |
| `rust-flake` | `pkgs.rustPlatform.buildRustPackage` |
| `python-flake` | `pkgs.stdenv.mkDerivation` with `pkgs.python3` |
| `nim-flake` | `pkgs.stdenv.mkDerivation` with `pkgs.nim` |

`bb build-flake` builds these through their own flake. The artefact
comes home in `_out/`, because a Nix build leaves its output in
`/nix/store` and the store is not in the tree.

## Running it

```bash
./run-matrix.sh                  # the whole matrix
./run-matrix.sh c-normal         # just this one
./run-matrix.sh --list           # what would run
```

The hosts are rented one at a time and destroyed as each run ends, so
the cost is one host at a time rather than twelve.

## The results

All twelve pass. Every artefact came home as a Linux ELF binary — or,
for Python, a wheel — and every host was destroyed.

[RESULTS.md](RESULTS.md) has the timings, and what the matrix found:
nine bugs that only a real build could find.
