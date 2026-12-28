#!/usr/bin/env bash
# gates.sh — every check there is. CI runs this script whole.
#
#   bash scripts/gates.sh                  # everything; logs in build/gates/
#   bash scripts/gates.sh elf fuzz         # some parts
#
# The parts run at the same time: hygiene, elf, aarch64, pe, bytes and fuzz. It needs qemu-aarch64 and wine for the other
# targets. At home a missing one is skipped by name; with $CI set, as on GitHub, that is a failure.
#
# A change to the bytes of a mipmap fails `bytes`. When it is meant, say so in the CHANGELOG and run
#   bash scripts/gates.sh golden
set -u
cd "$(dirname "$0")/.." || exit 2
OUT=build/gates
mkdir -p "$OUT"
export WINEDEBUG=-all

have() { command -v "$1" > /dev/null; }
bad() { echo "FAILED: $*"; exit 1; }
skip() { [ -z "${CI:-}" ] || bad "$* is needed here"; echo "SKIPPED: no $*"; }

part_hygiene() {
    local f
    cyrius deps --verify > "$OUT/deps.log" 2>&1 || { tail -5 "$OUT/deps.log"; bad "cyrius.lock"; }
    for f in src/*.cyr programs/*.cyr tests/*.*cyr scripts/probes/src/*.cyr; do
        cyrius fmt --check "$f" > /dev/null 2>&1 || bad "format of $f"
    done
    cyrius lint src/*.cyr programs/*.cyr tests/*.cyr > "$OUT/lint.log" 2>&1 || bad "lint"
    grep -q '^0 warnings total' "$OUT/lint.log" || { grep warn "$OUT/lint.log"; bad "lint"; }
    # src/lib.cyr and [lib] name the same modules in the same order.
    diff <(sed -n 's/^include "\(.*\)"$/\1/p' src/lib.cyr) <(sed -n '/^\[lib\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml) \
        || bad "src/lib.cyr and [lib] differ"
    cyrius distlib --check > "$OUT/dist.log" 2>&1 || { tail -5 "$OUT/dist.log"; bad "dist/hada.cyr is not current"; }
}

suites() { # suites <name> [flags...]
    local name=$1 log="$OUT/$1.log" n
    shift
    n=$(find tests -name '*.tcyr' | wc -l)
    cyrius test "$@" tests > "$log" 2>&1 || { grep -E 'FAIL|error' "$log" | head -10; bad "the suites on $name"; }
    grep -q "^$n passed, 0 failed" "$log" || bad "not all $n suites ran on $name"
    ! grep -q 'warning:' "$log" || { grep 'warning:' "$log" | head -5; bad "warnings on $name"; }
    tr -d '\r' < "$log" | awk '/^[0-9]+ passed, [0-9]+ failed \([0-9]+ total\)/ { s += $1 } END { print s " checks" }'
}
part_elf() { suites elf; }
part_aarch64() { if have qemu-aarch64; then suites aarch64 --aarch64; else skip qemu-aarch64; fi; }
# A Wine for one part, made once, with a server that stays until the part ends. When two parts share a server, or it
# leaves between two programs, a program can meet it on its way out: "wine client error: Connection reset by peer".
wine_ready() { # wine_ready <part>
    export WINEPREFIX="$PWD/$OUT/wine-$1"
    [ -f "$WINEPREFIX/system.reg" ] || { mkdir -p "$WINEPREFIX" && wineboot -i > /dev/null 2>&1; }
    wineserver -w
    wineserver -p
    trap 'wineserver -k' EXIT
}
part_pe() { if have wine; then wine_ready pe; suites pe --win; else skip wine; fi; }

# The digest of tests/chain.cyr's file on one target: digest <name> <how to run> [flags...]
digest() {
    local name=$1 how=$2 exe="$OUT/chain-$1"
    shift 2
    [ "$how" != wine ] || exe="$exe.exe"
    cyrius build "$@" tests/chain.cyr "$exe" > "$exe.log" 2>&1 || { tail -5 "$exe.log" >&2; return 1; }
    rm -f "$OUT/chain.bin"
    # shellcheck disable=SC2086 # nothing, or a command
    $how "./$exe" >&2 || return 1
    sha256sum < "$OUT/chain.bin" | cut -d' ' -f1
}
part_bytes() { # one target after the other: they write the same file
    local want got name
    want=$(cat tests/golden/chain.sha256)
    for name in elf aarch64 pe; do
        case $name in
            elf) got=$(digest elf "") ;;
            aarch64) have qemu-aarch64 || { skip qemu-aarch64; continue; }; got=$(digest aarch64 qemu-aarch64 --aarch64) ;;
            pe) have wine || { skip wine; continue; }; wine_ready bytes; got=$(digest pe wine --win) ;;
        esac || bad "writing the mipmaps on $name"
        [ "$got" = "$want" ] || bad "the bytes of the mipmaps on $name"
        echo "the bytes as recorded on $name"
    done
}

part_fuzz() {
    cyrius fuzz --poison tests > "$OUT/fuzz.log" 2>&1 || { tail -5 "$OUT/fuzz.log"; bad "fuzzing"; }
    grep -oE 'fuzz: [0-9].*' "$OUT/fuzz.log" | sed 's/fuzz: //'
}

if [ "${1:-}" = golden ]; then
    digest elf "" > tests/golden/chain.sha256 || exit 1
    cat tests/golden/chain.sha256
    exit 0
fi

PARTS=("$@")
[ $# -gt 0 ] || PARTS=(hygiene elf aarch64 pe bytes fuzz)
cyrius deps > "$OUT/resolve.log" 2>&1 || { tail -5 "$OUT/resolve.log"; exit 1; }
PIDS=()
for p in "${PARTS[@]}"; do
    declare -F "part_$p" > /dev/null || { echo "gates.sh: there is no part '$p'" >&2; exit 2; }
    ("part_$p") > "$OUT/$p.out" 2>&1 &
    PIDS+=($!)
done
FAILED=0
for i in "${!PARTS[@]}"; do
    if wait "${PIDS[$i]}"; then echo "=== ${PARTS[$i]}: ok"; else echo "=== ${PARTS[$i]}: FAILED"; FAILED=1; fi
    sed 's/^/    /' "$OUT/${PARTS[$i]}.out"
done
exit $FAILED
