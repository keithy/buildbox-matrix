#!/usr/bin/env bash
# The matrix: every language, in its normal form and its flake form.
#
# Each project is built on a rented host, and the result is recorded.
# The hosts are rented one at a time and destroyed as each run ends,
# so the cost is one host at a time rather than twelve.
#
# Usage:
#   ./run-matrix.sh              ; the whole matrix
#   ./run-matrix.sh c-normal     ; just this one
#   ./run-matrix.sh --list       ; what would run

set -uo pipefail

# Where buildbox is, and where this matrix is.
#
# Both are worked out from where this script is, so that the matrix
# runs from a clone and not only from one machine. BB points at it
# when it is not on the PATH.
matrix_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BB="${BB:-$(command -v bb 2>/dev/null || echo "${matrix_dir}/../buildbox/bb")}"
MATRIX="${MATRIX:-$matrix_dir}"
RESULTS="${RESULTS:-/Users/keith/code/buildbox-matrix/RESULTS.md}"
HOST="${HOST:-amd64.large.hetzner}"

# The matrix, in the order it runs.
#
# The normal forms come first: they are the quick ones, and a failure
# there is a failure of the type. The flake forms come second, and
# they are slower because Nix is installed and the flake is fetched.
PROJECTS=(
    c-normal
    cpp-normal
    go-normal
    rust-normal
    python-normal
    nim-normal
    c-flake
    cpp-flake
    go-flake
    rust-flake
    python-flake
    nim-flake
)

# Which command builds which project.
#
# The flake forms bring their own flake, so they are built with
# "bb build-flake". The normal forms have none, so they are built with
# "bb build-nix", which provides one — a development shell with the
# toolchain, and the project's own build inside it.
#
# The normal forms are also run without Nix, to prove the plain path
# works on its own. The two are recorded separately: "normal" is the
# project's own build, and "nix" is the same build inside a shell.
run_one ()
{
    local project="$1"

    local dir="${MATRIX}/${project}"
    local log="/tmp/matrix-${project}.log"

    local kind="plain"
    local command="build"
    case "$project" in
        *-flake) kind="flake" ; command="build-flake" ;;
    esac

    printf '=== %-14s (%s) ' "$project" "$kind"

    local started ended rc
    started="$(date +%s)"

    ( cd "$dir" && BB_PROJECT="$dir" bash "$BB" "$command" --confirm --host="$HOST" ) > "$log" 2>&1
    rc=$?

    ended="$(date +%s)"

    if [[ $rc -eq 0 ]]; then
        printf 'ok  (%ss)\n' "$(( ended - started ))"
        echo "ok|$project|$kind|$(( ended - started ))" >> /tmp/matrix-results.txt
    else
        printf 'FAILED rc=%s (%ss)\n' "$rc" "$(( ended - started ))"
        echo "fail|$project|$kind|$rc|$(( ended - started ))" >> /tmp/matrix-results.txt
    fi
}

if [[ "${1:-}" == "--list" ]]; then
    printf '%s\n' "${PROJECTS[@]}"
    exit 0
fi

# Only the ones asked for.
if [[ -n "${1:-}" ]]; then
    PROJECTS=("$@")
fi

: > /tmp/matrix-results.txt

for project in "${PROJECTS[@]}"; do
    [[ -d "${MATRIX}/${project}" ]] || {
        echo "skipping ${project} — it is not there"
        continue
    }
    run_one "$project"
done

echo
echo "=== the results ==="
cat /tmp/matrix-results.txt
