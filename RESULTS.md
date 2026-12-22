# The matrix

Twelve builds: six languages, each in its plain form and its flake
form. Each project is built on a rented host and the artefact comes
home.

The projects are in this directory. They are small — a greeting, and
something that builds it — because the matrix is about whether the
*mechanism* works, not about what it builds.

## The plain form

Each project has a Makefile, so `bb` uses the project's own mechanism
rather than the type's guess.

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

## The results

All twelve pass. Every artefact came home as a Linux ELF binary — or,
for Python, a wheel — and every host was destroyed.

| project | kind | time | |
|---|---|---|---|
| `c-normal` | plain | 87s | ok |
| `cpp-normal` | plain | 90s | ok |
| `go-normal` | plain | 99s | ok |
| `rust-normal` | plain | 121s | ok |
| `python-normal` | plain | 99s | ok |
| `nim-normal` | plain | 119s | ok |
| `c-flake` | flake | 123s | ok |
| `cpp-flake` | flake | 175s | ok |
| `go-flake` | flake | 148s | ok |
| `rust-flake` | flake | 165s | ok |
| `python-flake` | flake | 140s | ok |
| `nim-flake` | flake | 132s | ok |

The times are the whole run: rent, wait, sync, prep, build, release.
Most of it is the rent and the prep; the builds themselves took
seconds.

## Running it

```bash
./run-matrix.sh                  # the whole matrix
./run-matrix.sh c-normal         # just this one
./run-matrix.sh --list           # what would run
```

The hosts are rented one at a time and destroyed as each run ends, so
the cost is one host at a time rather than twelve.

## What the matrix found

Each of these was found by running a build, and none would have been
found by reading the code.

1. **The image's own setup is still running when the prep starts.**
   apt has two locks — one for the package lists and one for the dpkg
   frontend — and the cloud-init holds both. "Could not get lock
   /var/lib/apt/lists/lock" is not a failure of the build host, it is
   the build host starting up. The prep waits for both.

2. **The tools are installed through mise, and mise puts them in its
   own directory rather than on the PATH.** A build that runs outside
   mise's environment cannot see them: "make: go: No such file or
   directory" is what a Go project says when the compiler is
   installed but not on the PATH. So the build runs under
   `mise exec`.

3. **A dry run rented a real host.** The nested calls were all told
   `--confirm`, whatever the dry run said. A build host that is not
   destroyed is a bill that keeps arriving.

4. **The prep script arrives on standard input, and an installer
   reads it.** The Nix installer took the rest of the script as its
   input and then waited for more, for ever. The prep never finished,
   the host was never released, and the bill kept arriving — with the
   prep looking, from the outside, like it was still working.
   Everything the prep runs is now given `/dev/null` on its standard
   input.

5. **Nix's experimental features are off by default.** A plain `nix
   build` says "experimental Nix feature 'nix-command' is disabled" and
   stops. The prep turns them on, and turns the sandbox off, because
   a build that cannot build is worse than a build that is not quite
   as isolated.

6. **There is no `g++` in nixpkgs.** The C++ compiler is reached
   through `pkgs.stdenv.cc`, which is the standard environment with
   both compilers in it.

7. **A Nix build has no writable home.** Go's build cache lives in
   `$HOME` and Cargo keeps its registry there, and the sandbox has
   none: "failed to initialize build cache at
   /homeless-shelter/.cache/go-build: permission denied". They are
   set on the derivation, so that they are in the environment of
   every phase.

8. **A zip cannot hold a time before 1980,** and Nix normalises
   source timestamps to 1970: "ValueError: ZIP does not support
   timestamps before 1980". The Python wheel needed its file touched
   first.

9. **A Nix build leaves its output in the store,** and the store is
   not in the tree, so the artefact stayed on the host and the host
   was about to be destroyed. It is copied into `_out/` instead.
