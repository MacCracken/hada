#!/usr/bin/env bash
# gates.sh — every check there is. CI runs each platform on a machine of its own (.github/workflows/ci.yml).
#
#   bash scripts/gates.sh                               # everything; logs in build/gates/
#   bash scripts/gates.sh elf fuzz                      # some parts
#   TARGETS=pe bash scripts/gates.sh pe bytes command   # some parts, for one platform: elf, aarch64 or pe (Windows)
#   bash scripts/gates.sh tools                         # the command for each platform into build/release, for a release
#
# The parts run at the same time: hygiene, elf, aarch64, pe, bytes, command, engine, shelf, tools, fuzz, load and scene.
# elf, aarch64 and pe are the suites on these platforms. bytes, command, engine, shelf and tools look at $TARGETS, which
# is all three unless told otherwise.
#
# Cyrius's own command doesn't run on Windows, so the programs for it are made on Linux and run by Wine, or on Windows
# itself by Git's bash. Without PE both halves run one after the other:
#   TARGETS=pe PE=build bash scripts/gates.sh pe bytes command engine shelf tools    # on Linux: build/gates and build/release
#   TARGETS=pe PE=run bash scripts/gates.sh pe bytes command engine shelf tools      # with these folders, on Windows
#
# It needs qemu-aarch64 and wine for the other platforms, Khronos's ktx, on the PATH or in $KTX, for `load` and `scene`
# what scripts/build-load.sh names, and a graphics card or Mesa's software driver, and for `engine`, `shelf` and `scene`
# once a way to GitHub. At home what is missing is skipped by name; with $CI set, as on GitHub, that is a failure.
#
# A change to the bytes of a mipmap or a file fails `bytes`. When it is meant, say so in the CHANGELOG and run
#   bash scripts/gates.sh golden
set -u
cd "$(dirname "$0")/.." || exit 2
OUT=build/gates
mkdir -p "$OUT"
export WINEDEBUG=-all
KTX=${KTX:-$(command -v ktx || true)}
TARGETS=${TARGETS:-elf aarch64 pe}
PE=${PE:-build run}
# What programs for the other platforms run by, and what makes them. On a machine that is one they run by themselves.
QEMU=qemu-aarch64 ARM=--aarch64 WINE=wine
if [ "$(uname -m)" = aarch64 ]; then QEMU="" ARM=""; fi
case "$(uname -s)" in MINGW* | MSYS*) WINE="" ;; esac

have() { command -v "$1" > /dev/null; }
bad() { echo "FAILED: $*"; exit 1; }
on() { case " $TARGETS " in *" $1 "*) ;; *) return 1 ;; esac; }          # whether this platform is asked for
skip() { [ -z "${CI:-}" ] || bad "$* is needed here"; echo "SKIPPED: no $*"; }
can() { [ -z "$1" ] || have "$1" || { skip "$1"; return 1; }; }          # whether programs can be run by $1, or by themselves
pe_build() { on pe && [[ " $PE " = *" build "* ]]; }                      # the two halves for Windows
pe_run() { on pe && [[ " $PE " = *" run "* ]] && can "$WINE"; }
here() { [ "$PE" != run ]; }                                              # whether this is a machine that can build

part_hygiene() {
    local f
    cyrius deps --verify > "$OUT/deps.log" 2>&1 || { tail -5 "$OUT/deps.log"; bad "cyrius.lock"; }
    for f in src/*.cyr programs/*.cyr examples/*.cyr tests/*.*cyr tests/gpu/*.cyr tests/engine/*.cyr scripts/probes/src/*.cyr; do
        cyrius fmt --check "$f" > /dev/null 2>&1 || bad "format of $f"
    done
    # The same as `cyrius audit` asks for: no line is too long, and every function has a comment.
    for f in src/*.cyr programs/*.cyr examples/*.cyr tests/*.*cyr tests/gpu/*.cyr; do
        ! cyrius lint "$f" 2>&1 | grep -E 'warn line|NOT run' || bad "lint of $f"
        ! cyrius doc --check "$f" 2>&1 | grep 'undocumented:' || bad "a function without a comment in $f"
    done
    grep -q "^fn hada_version(): cstring { return \"$(tr -d '[:space:]' < VERSION)\"; }$" src/state.cyr \
        || bad "hada_version in src/state.cyr is not VERSION: a new version has to make every file again"
    # src/lib.cyr and [lib] name the same modules in the same order.
    diff <(sed -n 's/^include "\(.*\)"$/\1/p' src/lib.cyr) <(sed -n '/^\[lib\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml) \
        || bad "src/lib.cyr and [lib] differ"
    python3 scripts/reference.py --check || bad "the reference"
    cyrius distlib --check > "$OUT/dist.log" 2>&1 || { tail -5 "$OUT/dist.log"; bad "dist/hada.cyr is not current"; }
}

# The warnings in a build's log. mabda's Linux graphics calls don't exist on Windows; nothing of hada reaches them. The
# libraries' tables come to 144 KB, which cyrius advises against; when it is much more, look for the cause.
warnings() {
    grep 'warning:' "$1" | grep -v 'warning:lib/mabda.cyr:.* is not routed on CYRIUS_TARGET_WIN' \
        | grep -v 'warning: large static data (14[0-9]\{4\} bytes)'
}

suites() { # suites <name> [flags...]
    local name=$1 log="$OUT/$1.log" n
    shift
    n=$(find tests -name '*.tcyr' | wc -l)
    cyrius test "$@" tests > "$log" 2>&1 || { grep -E 'FAIL|error' "$log" | head -10; bad "the suites on $name"; }
    grep -q "^$n passed, 0 failed" "$log" || bad "not all $n suites ran on $name"
    ! warnings "$log" | head -5 | grep . || bad "warnings on $name"
    tr -d '\r' < "$log" | awk '/^[0-9]+ passed, [0-9]+ failed \([0-9]+ total\)/ { s += $1 } END { print s " checks" }'
}
part_elf() { suites elf; }
# qemu runs the suites, but no program that they start, and one of them has to know that.
part_aarch64() {
    can "$QEMU" || return 0
    [ -z "$QEMU" ] || export HADA_QEMU=1
    suites aarch64 ${ARM:+"$ARM"}
}
# The suites as programs, which `cyrius test` would make and run at once. Each has to say that all of its checks passed.
pe_suites() {
    local d=$OUT/pe f n=0 failed=0
    mkdir -p "$d"
    rm -f "${d:?}"/*.exe "${d:?}"/*.log
    one_suite() {
        local at
        at="$d/$(basename "$1" .tcyr)"
        printf 'include "lib/assert.cyr"\ninclude "%s"\n' "$1" > "$at.cyr"
        cyrius build --win "$at.cyr" "$at.exe" > "$at.build" 2>&1 || { tail -5 "$at.build"; bad "building $1"; }
        ! warnings "$at.build" | head -5 | grep . || bad "warnings in $1"
    }
    for f in tests/*.tcyr; do
        if [ $n -ge 4 ]; then wait -n || failed=1; n=$((n - 1)); fi
        one_suite "$f" &
        n=$((n + 1))
    done
    while [ $n -gt 0 ]; do wait -n || failed=1; n=$((n - 1)); done
    [ $failed -eq 0 ] || exit 1
}
pe_suites_run() {
    local d=$OUT/pe f at
    for f in tests/*.tcyr; do
        at="$d/$(basename "$f" .tcyr)"
        # shellcheck disable=SC2086 # nothing, or a command
        timeout 300 $WINE "./$at.exe" > "$at.log" 2>&1 \
            && tr -d '\r' < "$at.log" | grep -aE '^[0-9]+ passed, ' | tail -1 | grep -qE '^[1-9][0-9]* passed, 0 failed ' \
            || { grep -a 'FAIL' "$at.log" | head -5; tail -3 "$at.log"; bad "$f on Windows"; }
    done
    cat "$d"/*.log | tr -d '\r' | awk '/^[0-9]+ passed, [0-9]+ failed \([0-9]+ total\)/ { s += $1 } END { print s " checks" }'
}
# A Wine for one part, made once, with a server that stays until the part ends. When two parts share a server, or it
# leaves between two programs, a program can meet it on its way out: "wine client error: Connection reset by peer".
# Ubuntu has the server beside Wine's libraries, and not on the PATH: 26.04 in the first of these folders, 24.04 in the
# second. Where it is nowhere, Wine starts one by itself whenever it needs it.
wine_ready() { # wine_ready <part>
    [ -n "$WINE" ] || return 0                       # this is Windows
    export WINEPREFIX="$PWD/$OUT/wine-$1"
    [ -f "$WINEPREFIX/system.reg" ] || { mkdir -p "$WINEPREFIX" && wine wineboot -i > /dev/null 2>&1; }
    WINESERVER=$(PATH="$PATH:/usr/lib/$(uname -m)-linux-gnu/wine:/usr/lib/wine"; command -v wineserver) || return 0
    "$WINESERVER" -w
    "$WINESERVER" -p
    trap '"$WINESERVER" -k' EXIT
}
part_pe() {
    ! pe_build || pe_suites
    ! pe_run || { wine_ready pe; pe_suites_run; }
}

# The programs that write the mipmaps of tests/chain.cyr, the files of tests/files.cyr and small textures, on one target:
# writers <name> [flags...]
writers() {
    local name=$1 what exe
    shift
    for what in tests/chain tests/files examples/oak examples/stone examples/steel examples/cloth; do
        exe="$OUT/${what#*/}-$name"
        [ "$name" != pe ] || exe="$exe.exe"
        cyrius build "$@" "$what.cyr" "$exe" > "$exe.log" 2>&1 || { tail -5 "$exe.log" >&2; return 1; }
        ! warnings "$exe.log" >&2 || return 1
    done
}
# Runs them, and prints the digests of what they write: digests <name> <how to run>
digests() {
    local name=$1 how=$2 what exe
    rm -rf "${OUT:?}/chain.bin" "${OUT:?}/files"
    mkdir -p "$OUT/files"
    for what in chain files; do
        exe="$OUT/$what-$name"
        [ "$name" != pe ] || exe="$exe.exe"
        # shellcheck disable=SC2086 # nothing, or a command
        $how "./$exe" >&2 || return 1
    done
    for what in "oak --set rings=4" stone steel cloth; do
        exe="$OUT/${what%% *}-$name"
        [ "$name" != pe ] || exe="$exe.exe"
        # shellcheck disable=SC2086 # nothing, or a command, and perhaps options
        $how "./$exe" build "$OUT/files" --set size=64 ${what#"${what%% *}"} > /dev/null || return 1
    done
    (cd "$OUT" && sha256sum chain.bin files/* | sed 's/^\([0-9a-f]*\) \*/\1  /')          # Git's marks files with a *
}
part_bytes() { # one target after the other: they write the same files
    local name
    for name in $TARGETS; do
        case $name in
            elf) writers elf && digests elf "" > "$OUT/elf.sums" ;;
            aarch64) can "$QEMU" || continue
                writers aarch64 ${ARM:+"$ARM"} && digests aarch64 "$QEMU" > "$OUT/aarch64.sums" ;;
            pe) ! pe_build || writers pe --win || bad "building for Windows"
                pe_run || continue
                wine_ready bytes
                digests pe "$WINE" > "$OUT/pe.sums" ;;
        esac || bad "writing the files on $name"
        diff "$OUT/$name.sums" tests/golden/files.sha256 || bad "the bytes on $name"
        echo "$(wc -l < "$OUT/$name.sums") files as recorded on $name"
    done
    on elf || return 0                               # the files are the same: once is enough for the validator
    if [ -z "$KTX" ]; then skip "ktx, Khronos's tool"; return; fi
    for name in "$OUT"/files/*.ktx2; do
        "$KTX" validate --warnings-as-errors "$name" > "$name.txt" 2>&1 || { cat "$name.txt"; bad "Khronos's validator on $name"; }
    done
    echo "Khronos's validator: no errors, no warnings"
}

# The command: what it writes, on Linux and Windows, and what it says to a wrong command line.
part_command() {
    if here; then
        command_here
        ! on pe || command_pe_build
    fi
    ! pe_run || { wine_ready command; command_pe_run; }
}
command_here() {
    local hada=$OUT/hada d=$OUT/command i
    rm -rf "$d"
    mkdir -p "$d"
    cyrius build programs/hada.cyr "$hada" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building hada"; }
    "$hada" convert tests/images/ramp.png "$d/one.ktx2" --kind color --jobs 1 > "$d/told" || bad "converting an image"
    # 13 blocks of 16 bytes behind 272 bytes: header 80, five levels 120, descriptor 44, key 28.
    [ "$(cat "$d/told")" = "$d/one.ktx2: 16 x 8, 5 levels, BC7, 480 bytes" ] || { cat "$d/told"; bad "what it says"; }
    for i in "--jobs 8" "--effort normal" "--format bc7"; do
        # shellcheck disable=SC2086 # the options are words
        "$hada" convert tests/images/ramp.png "$d/other.ktx2" --kind color $i > /dev/null || bad "converting with $i"
        cmp "$d/one.ktx2" "$d/other.ktx2" || bad "other bytes with $i"
    done
    "$hada" convert tests/images/plain.jpg "$d/draft.ktx2" --effort draft --kind color | grep -q ' BC1, ' || bad "a draft"
    for i in "color BC7" "normal BC5" "orm BC7" "height BC4" "mask BC4" "orm BC1 --effort draft" "normal BC7 --format bc7"; do
        # shellcheck disable=SC2086 # the words of $i are the kind, the format to expect, and options
        set -- $i
        "$hada" convert tests/images/ramp.png "$d/$1.ktx2" --kind "$1" ${3:+$3 $4} | grep -q " $2, " || bad "the kind: $i"
    done
    "$hada" convert tests/images/ramp.png "$d/slopes.png" --kind normal --from height --depth 0.1 > "$d/told" || bad "slopes"
    grep -q ': 16 x 8, PNG, ' "$d/told" || { cat "$d/told"; bad "what it says of a PNG"; }
    "$hada" convert "$d/slopes.png" "$d/a.ktx2" --kind normal > /dev/null || bad "reading its own PNG"
    "$hada" convert tests/images/ramp.png "$d/b.ktx2" --kind normal --from height --depth 0.1 > /dev/null || bad "slopes, KTX2"
    cmp "$d/a.ktx2" "$d/b.ktx2" || bad "slopes by way of a PNG"
    "$hada" convert tests/images/ramp.png "$d/b.ktx2" --kind normal --from height --depth 0.1 --once > /dev/null || bad "--once"
    ! cmp -s "$d/a.ktx2" "$d/b.ktx2" || bad "--once does nothing"
    # Heights with 16 bits that rise by 16 of 65535 a texel: everywhere the same direction, 126, 128, 255. The rules say
    # the same as the command.
    mkdir -p "$d/deep/art"
    python3 - "$d/deep/art/hill.png" <<'PY'
import struct, sys, zlib
rows = b"".join(b"\0" + b"".join(struct.pack(">H", 16 * x) for x in range(64)) for y in range(16))
part = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", 64, 16, 16, 0, 0, 0, 0))
    + part(b"IDAT", zlib.compress(rows)) + part(b"IEND", b""))
PY
    "$hada" convert "$d/deep/art/hill.png" "$d/hill.png" --kind normal --from height --depth 1 --once > /dev/null || bad "deep heights"
    python3 - "$d/hill.png" <<'PY' || bad "a gentle slope comes in steps"
import sys, zlib
f = open(sys.argv[1], "rb").read()
at, packed = 8, b""
while at < len(f):
    n = int.from_bytes(f[at:at + 4], "big")
    if f[at + 4:at + 8] == b"IDAT": packed += f[at + 8:at + 8 + n]
    at += n + 12
rows, line, above = zlib.decompress(packed), 1 + 4 * 64, bytes(4 * 64)
for y in range(16):
    kind, row = rows[y * line], bytearray(rows[y * line + 1:(y + 1) * line])
    for i in range(len(row)):
        a, b, c = (row[i - 4], above[i], above[i - 4]) if i > 3 else (0, above[i], 0)
        p = a + b - c
        near = min((a, b, c), key=lambda v: abs(p - v))
        row[i] = (row[i] + (0, a, b, (a + b) // 2, near)[kind]) & 255
    assert row == bytes((126, 128, 255, 255)) * 64, (y, bytes(row[:16]))
    above = row
PY
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "normal"' 'from = "height"' 'depth = 1' \
        'once = true' 'as = "png"' > "$d/deep/hada.cyml"
    "$hada" build "$d/deep/hada.cyml" > /dev/null && cmp "$d/hill.png" "$d/deep/made/hill.png" || bad "deep heights by rules"
    # A cut-out of uneven opacity: its average is too even for a cut at 0.8. The rules say the same as the command.
    mkdir -p "$d/leaf/art"
    python3 - "$d/leaf/art/leaf.png" <<'PY'
import struct, sys, zlib
rows = b"".join(b"\0" + b"".join(bytes((40, 160, 60, (x * 73 + y * 151 + x * y * 31) % 256)) for x in range(32)) for y in range(32))
part = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", 32, 32, 8, 6, 0, 0, 0))
    + part(b"IDAT", zlib.compress(rows)) + part(b"IEND", b""))
PY
    "$hada" convert "$d/leaf/art/leaf.png" "$d/a.ktx2" --kind color > /dev/null || bad "a cut-out"
    "$hada" convert "$d/leaf/art/leaf.png" "$d/c.ktx2" --kind color --cutoff 0.8 > /dev/null || bad "--cutoff"
    ! cmp -s "$d/a.ktx2" "$d/c.ktx2" || bad "--cutoff does nothing"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' 'cutoff = 0.8' > "$d/leaf/hada.cyml"
    "$hada" build "$d/leaf/hada.cyml" > /dev/null && cmp "$d/c.ktx2" "$d/leaf/made/leaf.ktx2" || bad "a cutoff by rules"
    "$hada" pack "$d/orm.ktx2" --roughness tests/images/ramp.png --metalness 0.5 | grep -q ' BC7, ' || bad "pack"
    "$hada" pack "$d/orm.png" --roughness 1 --occlusion tests/images/ramp.png | grep -q ' PNG, ' || bad "pack to a PNG"
    "$hada" pack "$d/orm.ktx2" --roughness tests/images/ramp.png --occlusion tests/images/plain.jpg > /dev/null 2>&1
    [ $? -eq 1 ] || bad "maps of different sizes"
    rm -f "$d/none.ktx2"
    for i in nothing.png tests/images/huge.png tests/images/make.py "tests/images/ramp.png --format bc1"; do
        # shellcheck disable=SC2086 # an image, and perhaps options
        "$hada" convert ${i%% *} "$d/none.ktx2" --kind color ${i#"${i%% *}"} > /dev/null 2>&1
        [ $? -eq 1 ] && [ ! -e "$d/none.ktx2" ] || bad "an image that can't be converted: $i"
    done
    for i in version --version; do
        [ "$("$hada" $i)" = "hada $(tr -d '[:space:]' < VERSION)" ] || bad "what hada $i says"
    done
    for i in "" "version 1" "versions" "convert" "turn a.png b.ktx2 --kind color" "convert a.png b.ktx2" "convert a.png b.jpg --kind color" \
        "convert a.png b.ktx2 --kind colour" "convert a.png b.ktx2 --kind color --jobs 0" "convert a.png b.ktx2 --kind" \
        "convert a.png b.ktx2 --kind color --jobs 65" "convert a.png b.ktx2 c --kind color" "convert a.png .ktx2 --kind color" \
        "convert a.png b.ktx2 --kind color --effort high" "convert a.png b.ktx2 --kind color --format bc4" \
        "convert a.png b.ktx2 --kind mask --format bc7" "convert a.png b.ktx2 --kind orm --format bc6" \
        "convert a.png b.png --kind color --size 3" "convert a.png b.png --kind color --effort best" "convert a.png b.png --kind color --jobs 2" "convert a.png b.cyr --kind color --effort best" \
        "convert a.png b.ktx2 --kind color --from height" "convert a.png b.ktx2 --kind normal --from color" \
        "convert a.png b.ktx2 --kind normal --depth 0.1" "convert a.png b.ktx2 --kind normal --once" \
        "convert a.png b.ktx2 --kind normal --from height --depth 0" "convert a.png b.ktx2 --kind normal --from height --depth 1x" \
        "convert a.png b.ktx2 --kind color --cutoff 0" "convert a.png b.ktx2 --kind color --cutoff 1.1" \
        "convert a.png b.ktx2 --kind mask --cutoff 0.5" "convert a.png b.ktx2 --kind color --cutoff x" \
        "pack a.ktx2 --roughness a.png --cutoff 0.5" "atlas a.ktx2 b.png --kind color --cutoff 0.5" \
        "convert a.png b.ktx2 --kind color --roughness 1" "pack a.ktx2" "pack a.ktx2 --roughness 1" \
        "pack a.ktx2 --occlusion a.png" "pack a.ktx2 --roughness a.png --metalness 2" "pack a.ktx2 b.ktx2 --roughness a.png" \
        "pack a.ktx2 --roughness a.png --kind orm" "pack a.ktx2 --roughness a.png --format bc4"; do
        # shellcheck disable=SC2086 # the options are words
        "$hada" $i > /dev/null 2>&1
        [ $? -eq 2 ] || bad "a wrong command line: $i"
    done
    "$hada" check tests/images/ramp.png --kind color > "$d/told" || bad "check, of an image without a problem"
    [ "$(cat "$d/told")" = "1 image, 0 problems" ] || { cat "$d/told"; bad "what check says of it"; }
    "$hada" check --kind color tests/images > "$d/told"
    [ $? -eq 1 ] || bad "check, of a folder with problems"
    # In the order of their names; make.py is no image.
    [ "$(cut -d: -f1,2 "$d/told" | tr '\n' ' ')" = \
        "tests/images/huge.png: unreadable tests/images/two.gif: odd-sides 5 images, 2 problems " ] \
        || { cat "$d/told"; bad "what check says of a folder"; }
    "$hada" check "$d/slopes.png" "$d/orm.png" --kind color | grep -q "slopes.png: looks-normal: " || bad "a normal map as colors"
    # A folder by rules: images of four kinds, one left out, one as PNG, and into a folder that isn't there yet.
    mkdir -p "$d/game/art/walls" "$d/game/art/old"
    cp tests/images/ramp.png "$d/game/art/walls/a-orm.png"
    cp tests/images/ramp.png "$d/game/art/walls/a-height.png"
    cp tests/images/plain.jpg "$d/game/art/B.JPG"
    cp tests/images/huge.png "$d/game/art/old/"
    printf '%s\n' 'from = "art"' 'to = "made/new"' '[[rule]]' 'match = "*"' 'kind = "color"' '[[rule]]' 'match = "*-orm.png"' \
        'kind = "orm"' '[[rule]]' 'match = "*-height.png"' 'kind = "normal"' 'from = "height"' 'depth = 0.1' '[[rule]]' \
        'match = "walls/"' 'size = 8' '[[rule]]' 'match = "B.*"' 'as = "png"' '[[rule]]' 'match = "old/"' 'skip = true' \
        > "$d/game/hada.cyml"
    (cd "$d/game" && ../../hada build) > "$d/told" || { cat "$d/told"; bad "build"; }
    [ "$(sed 's/, [0-9]* bytes//' "$d/told" | tr '\n' '|')" = "made/new/B.png: 16 x 16, PNG|made/new/walls/a-height.ktx2: \
8 x 4, 4 levels, BC5|made/new/walls/a-orm.ktx2: 8 x 4, 4 levels, BC7|3 files made|" ] || { cat "$d/told"; bad "what build says"; }
    "$hada" convert "$d/game/art/walls/a-orm.png" "$d/orm8.ktx2" --kind orm --size 8 > /dev/null
    cmp "$d/orm8.ktx2" "$d/game/made/new/walls/a-orm.ktx2" || bad "build and convert make different files"
    i=$(stat -c '%i %Y' "$d/game/made/new/"*.* "$d/game/made/new/walls/"*)
    (cd "$d/game" && ../../hada build) | grep -qx "0 files made, 3 unchanged" || bad "a second build does something"
    [ "$i" = "$(stat -c '%i %Y' "$d/game/made/new/"*.* "$d/game/made/new/walls/"*)" ] || bad "a second build writes a file"
    cp "$d/game/made/new/hada.state" "$d/linux.state"
    # The report as JSON, with a file of each state.
    echo x >> "$d/game/made/new/B.png"
    mv "$d/game/art/walls/a-orm.png" "$d/orm.png"
    head -c 60 tests/images/ramp.png > "$d/game/art/cut \"off\".png"
    "$hada" build "$d/game/hada.cyml" --json > "$d/told"
    [ $? -eq 1 ] || bad "build --json with an image that fails"
    python3 - "$d/told" <<'PY' || { cat "$d/told"; bad "the report as JSON"; }
import json, sys
r = json.load(open(sys.argv[1]))
assert [r[k] for k in ("made", "unchanged", "failed", "left_over", "removed")] == [1, 1, 1, 1, 0], r
f = {x["file"].rsplit("/", 1)[1]: x for x in r["files"]}
assert f["B.png"]["state"] == "made" and f["B.png"]["width"] == 16 and f["B.png"]["format"] == "PNG", f
assert f["a-height.ktx2"]["state"] == "unchanged" and f["a-height.ktx2"]["bytes"] > 100, f
assert f['cut "off".ktx2']["state"] == "failed" and "damaged" in f['cut "off".ktx2']["error"], f
assert f["a-orm.ktx2"]["state"] == "left_over" and "image" not in f["a-orm.ktx2"], f
PY
    rm "$d/game/art/cut \"off\".png"
    "$hada" build "$d/game/hada.cyml" --prune | tail -1 | grep -qx "0 files made, 2 unchanged, 1 removed" || bad "--prune"
    [ ! -e "$d/game/made/new/walls/a-orm.ktx2" ] || bad "--prune leaves the file"
    mv "$d/orm.png" "$d/game/art/walls/a-orm.png"
    "$hada" build "$d/game/hada.cyml" --again | tail -1 | grep -qx "3 files made" || bad "--again"
    cmp "$d/linux.state" "$d/game/made/new/hada.state" || bad "the same files with another state"
    (cd "$d/game" && ../../hada build --effort draft --jobs 2) | grep -q 'a-orm.ktx2: 8 x 4, 4 levels, BC1, ' || bad "a draft"
    sed 's/kind = "orm"/kind = "omr"/' "$d/game/hada.cyml" > "$d/game/wrong.cyml"
    "$hada" build "$d/game/wrong.cyml" 2>&1 | grep -q 'game/wrong.cyml: rule 2: kind: it has to be "color", ' || bad "a slip in the rules"
    "$hada" build "$d/game/wrong.cyml" --json | python3 -c 'import json, sys
e = json.load(sys.stdin)["error"]
assert e["rule"] == 2 and e["at"] == "kind" and "\"color\"" in e["text"], e' || bad "a slip in the rules, as JSON"
    sed 's/kind = "color"/size = 16/; s/made/none/' "$d/game/hada.cyml" > "$d/game/wrong.cyml"
    "$hada" build "$d/game/wrong.cyml" > /dev/null 2> "$d/told"
    [ $? -eq 1 ] && [ ! -e "$d/game/none" ] && grep -q '^hada: .*game/art/B.JPG: no rule says what kind' "$d/told" \
        || { cat "$d/told"; bad "an image without a kind"; }
    cp tests/images/huge.png "$d/game/art/"
    "$hada" build "$d/game/hada.cyml" 2>&1 | tail -1 | grep -qx "2 files made, 1 unchanged, 1 failed" || bad "one image that fails among others"
    # Texels as a source file: a program that includes them finds the very texels of the image, and an atlas its places.
    "$hada" convert tests/images/ramp.png "$d/ramp-1.cyr" --kind color | grep -q "ramp-1.cyr: 16 x 8, Cyrius, " || bad "a source file"
    "$hada" convert tests/images/ramp.png "$d/bytes.cyr" --kind mask > /dev/null || bad "a source file of bytes"
    mkdir -p "$d/pair"
    cp tests/images/ramp.png "$d/pair/a b.png"
    cp tests/images/plain.jpg "$d/pair/c.jpg"
    "$hada" atlas "$d/sheet.cyr" "$d/pair" --kind color > /dev/null || bad "an atlas as a source file"
    for i in ramp-1 bytes sheet; do
        cyrius fmt --check "$d/$i.cyr" > /dev/null || bad "the format of $i.cyr"
        ! cyrius lint "$d/$i.cyr" 2>&1 | grep -E 'warn line|NOT run' || bad "lint of $i.cyr"
    done
    cat > "$d/reader.cyr" <<CYR
include "src/lib.cyr"
include "$d/ramp-1.cyr"
include "$d/bytes.cyr"
include "$d/sheet.cyr"
fn word(im: *HadaImage, i): i64 {
    var p = im.pixels + 4 * i;
    return (load8(p + 3) << 24) | (load8(p) << 16) | (load8(p + 1) << 8) | load8(p + 2);
}
fn main() {
    alloc_init();
    var a: HadaImage;
    var c: HadaImage;
    hada_image_init(&a);
    hada_image_init(&c);
    hada_read(&a, "tests/images/ramp.png", 0);
    hada_read(&c, "tests/images/plain.jpg", 0);
    if (RAMP_1_WIDTH != 16 || RAMP_1_HEIGHT != 8 || SHEET_PLACES != 2) { return 1; }
    for (var i = 0; i < 128; i = i + 1) {
        if ((load32(&ramp_1_texels + 4 * i) & 0xFFFFFFFF) != word(&a, i)) { return 2; }
        if (load8(&bytes_texels + i) != load8(a.pixels + 4 * i)) { return 3; }
    }
    for (var k = 0; k < 2; k = k + 1) {
        var im: *HadaImage = &a;
        if (k == SHEET_PLACE_C) { im = &c; }
        var at = &sheet_places + 16 * k;
        if (load32(at + 8) != im.width || load32(at + 12) != im.height) { return 4; }
        for (var i = 0; i < im.width * im.height; i = i + 1) {
            var x = load32(at) + i % im.width;
            var y = load32(at + 4) + i / im.width;
            if ((load32(&sheet_texels + 4 * (y * SHEET_WIDTH + x)) & 0xFFFFFFFF) != word(im, i)) { return 5; }
        }
    }
    return 10 + SHEET_PLACE_A_B;
}
var r = main();
sys_exit_group(r);
CYR
    cyrius build "$d/reader.cyr" "$d/reader" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "a program that includes texels"; }
    "$d/reader"
    [ $? -eq 10 ] || bad "a program finds other texels in its source file"
    # An atlas, by the command and by rules: the same files. Its table says where each image lies.
    mkdir -p "$d/game/art/icons"
    for i in 1 2 3; do cp tests/images/plain.jpg "$d/game/art/icons/i$i.jpg"; done
    cp tests/images/ramp.png "$d/game/art/icons/r.png"
    "$hada" atlas "$d/icons.ktx2" "$d/game/art/icons" --kind color --gap 2 > "$d/told" || bad "atlas"
    [ "$(sed 's/, [0-9]* bytes//' "$d/told" | tr '\n' '|')" = "$d/icons.ktx2: 64 x 32, 2 levels, BC7|$d/icons.json: \
the places of 4 images|" ] || { cat "$d/told"; bad "what atlas says"; }
    python3 - "$d/icons.json" <<'PY' || { cat "$d/icons.json"; bad "the table of an atlas"; }
import json, sys
t = json.load(open(sys.argv[1]))
assert (t["width"], t["height"]) == (64, 32) and [p["name"] for p in t["places"]] == ["i1", "i2", "i3", "r"], t
assert t["places"][3]["width"] == 16 and t["places"][3]["height"] == 8 and all(p["x"] % 2 == 0 for p in t["places"]), t
PY
    printf '%s\n' '[[atlas]]' 'file = "sheets/icons"' 'match = "icons/"' 'kind = "color"' 'gap = 2' >> "$d/game/hada.cyml"
    rm "$d/game/art/huge.png"
    "$hada" build "$d/game/hada.cyml" | tail -1 | grep -qx "1 file made, 3 unchanged" || bad "an atlas by rules"
    sed 's#"name":"icons/#"name":"#' "$d/game/made/new/sheets/icons.json" | cmp - "$d/icons.json" || bad "another table by rules"
    cmp "$d/icons.ktx2" "$d/game/made/new/sheets/icons.ktx2" || bad "another atlas by rules"
    "$hada" build "$d/game/hada.cyml" --json | python3 -c 'import json, sys
r = json.load(sys.stdin)
assert r["unchanged"] == 4 and r["files"][0]["table"].endswith("icons.json") and len(r["files"][0]["images"]) == 4, r' \
        || bad "an atlas in the report"
    cp tests/images/huge.png "$d/game/art/icons/"
    "$hada" build "$d/game/hada.cyml" 2>&1 | grep -q "art/icons/huge.png: the image is larger" || bad "the image at fault in an atlas"
    rm "$d/game/art/icons/huge.png"
    # Packs by rules: the same file as from the command, and one that lacks an image is told by that image.
    mkdir -p "$d/packs/art/walls"
    cp tests/images/ramp.png "$d/packs/art/walls/steel-rough.png"
    cp tests/images/ramp.bmp "$d/packs/art/walls/steel-metal.bmp"
    cp tests/images/ramp.png "$d/packs/art/stone-rough.png"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[pack]]' 'file = "*-orm"' 'roughness = "*-rough.png"' 'metalness = "*-metal.bmp"' \
        '[[pack]]' 'file = "*-orm"' 'roughness = "*-rough.png"' 'occlusion = 0.5' > "$d/packs/hada.cyml"
    (cd "$d/packs" && ../../hada build) > "$d/told" || { cat "$d/told"; bad "build with packs"; }
    [ "$(sed 's/, [0-9]* bytes//' "$d/told" | tr '\n' '|')" = "made/walls/steel-orm.ktx2: 16 x 8, 5 levels, BC7|made/stone-orm.ktx2: \
16 x 8, 5 levels, BC7|2 files made|" ] || { cat "$d/told"; bad "what build says of packs"; }
    "$hada" pack "$d/steel.ktx2" --roughness tests/images/ramp.png --metalness tests/images/ramp.bmp > /dev/null
    "$hada" pack "$d/stone.ktx2" --roughness tests/images/ramp.png --occlusion 0.5 > /dev/null
    cmp "$d/steel.ktx2" "$d/packs/made/walls/steel-orm.ktx2" && cmp "$d/stone.ktx2" "$d/packs/made/stone-orm.ktx2" \
        || bad "build and pack make different files"
    rm "$d/packs/art/walls/steel-rough.png"
    "$hada" build "$d/packs/hada.cyml" 2>&1 | grep -q "art/walls/steel-rough.png: a pack needs this image" || bad "an image that a pack lacks"
    "$hada" build "$d/packs/hada.cyml" --json | python3 -c 'import json, sys
r = json.load(sys.stdin)
f = r["files"][0]
assert r["failed"] == 1 and len(f["images"]) == 2 and f["at"] == f["images"][0] and "table" not in f, r' || bad "a pack in the report"
    cp tests/images/ramp.png "$d/packs/art/walls/steel-rough.png"
    for i in "atlas" "atlas a.ktx2" "atlas a.ktx2 b.png" "atlas a.jpg b.png --kind color" "atlas a.ktx2 b.png --kind color --gap 3" \
        "atlas a.ktx2 b.png --kind color --gap x" "atlas a.ktx2 b.png --kind color --format bc5" "atlas --kind color a.ktx2" \
        "build a.cyml b.cyml" "build --size 8" "build --all" "build --outside=1" "build --jobs" "build --effort high"; do
        # shellcheck disable=SC2086 # the options are words
        "$hada" $i > /dev/null 2>&1
        [ $? -eq 2 ] || bad "a wrong command line: $i"
    done
    "$hada" check nothing.png > /dev/null
    [ $? -eq 1 ] || bad "check, of a file that isn't there"
    # Folders from strangers (docs/audit/2026-12-31-audit.md). Files go outside of the folder of the rules, or through a
    # link, only when that is allowed; a pipe isn't waited for; and no name gives orders to the terminal.
    mkdir -p "$d/strange/art" "$d/mine"
    cp tests/images/ramp.png "$d/strange/art/package.png"
    echo '{"name": "mine"}' > "$d/mine/package.json"
    printf '%s\n' 'from = "art"' 'to = "../mine"' '[[atlas]]' 'file = "package"' 'match = "*"' 'kind = "color"' > "$d/strange/hada.cyml"
    (cd "$d/strange" && ../../hada build) > "$d/told" 2>&1
    [ $? -eq 1 ] && [ "$(cat "$d/told")" = "hada: ../mine: the files would leave the folder of the rules, or go through a link: \
--outside allows it" ] && [ "$(ls -A "$d/mine")" = package.json ] && grep -q mine "$d/mine/package.json" || { cat "$d/told"; bad "files for another folder"; }
    "$hada" build "$d/strange/hada.cyml" --json | python3 -c 'import json, sys
e = json.load(sys.stdin)["error"]
assert e["file"].endswith("/mine") and "--outside" in e["text"], e' || bad "files for another folder, in the report"
    "$hada" check "$d/strange/hada.cyml" | tail -1 | grep -q "^1 image, " || bad "check, of files for another folder"
    (cd "$d/strange" && ../../hada build --outside) | grep -qx "1 file made" || bad "--outside"
    ln -s ../mine "$d/strange/made"
    sed -i 's#"../mine"#"made"#' "$d/strange/hada.cyml"
    (cd "$d/strange" && ../../hada build 2>&1) | grep -q "^hada: made: the files would leave" || bad "files through a link"
    unlink "$d/strange/made"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' > "$d/strange/hada.cyml"
    mkfifo "$d/strange/art/pipe.png"
    (cd "$d/strange" && timeout 20 ../../hada build) > "$d/told" 2>&1
    [ $? -eq 1 ] && grep -qx "hada: art/pipe.png: the file can't be read" "$d/told" && grep -qx "1 file made, 1 failed" "$d/told" \
        || { cat "$d/told"; bad "a pipe among the images"; }
    timeout 20 "$hada" check "$d/strange/art" --kind mask | grep -q "pipe.png: unreadable: the file can't be read" || bad "check, of a pipe"
    unlink "$d/strange/art/pipe.png"
    cp tests/images/ramp.png "$d/strange/art/$(printf 'b\344d.png')"
    "$hada" build "$d/strange/hada.cyml" --json | python3 -c 'import json, sys
r = json.loads(sys.stdin.buffer.read().decode())
assert r["made"] == 1 and any("b\ufffdd" in f["file"] for f in r["files"]), r' || bad "a name that is no UTF-8, in the report"
    cp tests/images/ramp.png "$d/strange/art/$(printf 'x\033[2J\ny.png')"
    "$hada" build "$d/strange/hada.cyml" > "$d/told" 2>&1
    [ $? -eq 1 ] && grep -q 'art/x?\[2J?y.png: its name has a control character in it' "$d/told" && [ "$(wc -l < "$d/told")" -eq 1 ] \
        || { cat -v "$d/told"; bad "a name with control characters"; }
    # The same rules in TOML: by name, and where build finds no hada.cyml. With both it takes hada.cyml.
    mkdir -p "$d/both/art"
    cp tests/images/ramp.png "$d/both/art"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' > "$d/both/hada.toml"
    (cd "$d/both" && ../../hada build) | tail -1 | grep -qx "1 file made" || bad "a hada.toml without being told"
    "$hada" build "$d/both/hada.toml" | tail -1 | grep -qx "0 files made, 1 unchanged" || bad "a hada.toml by name"
    "$hada" check "$d/both/hada.toml" | tail -1 | grep -q '^1 image, ' || bad "check, by a hada.toml"
    sed 's/made/other/' "$d/both/hada.toml" > "$d/both/hada.cyml"
    (cd "$d/both" && ../../hada build) | grep -q '^other/ramp.ktx2: ' || bad "hada.cyml before hada.toml"
    # By rules: as what they make of each image, and what the plan lacks. ramp.png is colored and partly transparent.
    mkdir -p "$d/look/art"
    cp tests/images/ramp.png "$d/look/art/a-height.png"
    cp tests/images/two.gif "$d/look/art/b.gif"
    cp tests/images/huge.png "$d/look/art/c.png"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*.gif"' 'kind = "color"' '[[rule]]' 'match = "*-height.png"' \
        'kind = "normal"' 'from = "height"' 'repeats = true' > "$d/look/hada.cyml"
    (cd "$d/look" && ../../hada check hada.cyml) > "$d/told"
    [ $? -eq 1 ] && [ "$(cut -d: -f1,2 "$d/told" | tr '\n' '|')" = "art/a-height.png: opacity|art/a-height.png: colored|\
art/a-height.png: seam-sides|art/b.gif: odd-sides|art/c.png: rules|art/c.png: unreadable|3 images, 6 problems|" ] || { cat "$d/told"; bad "what check says by rules"; }
    [ ! -e "$d/look/made" ] || bad "check makes a file"
    sed 's/art/fine/; s/\*.gif/*/; s/-height.png/.png/' "$d/look/hada.cyml" > "$d/look/fine.cyml"
    mkdir -p "$d/look/fine"
    cp tests/images/plain.jpg "$d/look/fine/"
    "$hada" check "$d/look/fine.cyml" > "$d/told" || { cat "$d/told"; bad "check, by rules without a problem"; }
    [ "$(cat "$d/told")" = "1 image, 0 problems" ] || { cat "$d/told"; bad "what check says of it"; }
    rm "$d/packs/art/walls/steel-rough.png"
    "$hada" check "$d/packs/hada.cyml" > "$d/told"
    [ $? -eq 1 ] && grep -q "steel-rough.png: rules: a pack needs this image" "$d/told" && [ "$(tail -1 "$d/told")" = "2 images, 4 problems" ] \
        || { cat "$d/told"; bad "check, of a pack that lacks an image"; }
    cp tests/images/ramp.png "$d/packs/art/walls/steel-rough.png"
    echo 'form = "art"' > "$d/look/wrong.cyml"
    "$hada" check "$d/look/wrong.cyml" 2> "$d/told"
    [ $? -eq 1 ] && grep -q "look/wrong.cyml: form: there is no such key" "$d/told" || { cat "$d/told"; bad "check, by wrong rules"; }
    for i in "check a.cyml --kind color" "check --repeats a.cyml" "check" "check --kind color" "check a.png --kind" "check a.png --kind wood" "check a.png --jobs 2"; do
        # shellcheck disable=SC2086 # the options are words
        "$hada" $i > /dev/null 2>&1
        [ $? -eq 2 ] || bad "a wrong command line: $i"
    done
    echo "the command converts, packs, checks, builds, makes atlases and source files, refuses and explains"
    cyrius build examples/patterns.cyr "$OUT/patterns" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building patterns"; }
    "$OUT/patterns" "$d/patterns.png" || bad "drawing the patterns"
    cmp "$d/patterns.png" docs/images/patterns.png || bad "docs/images/patterns.png is not what examples/patterns.cyr draws"
    cyrius build examples/oak.cyr "$OUT/oak" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building oak"; }
    "$OUT/oak" build "$d/new/oak" --png --set size=512 > /dev/null || bad "oak, into a folder that isn't there yet"
    cmp "$d/new/oak/oak-color.png" docs/images/oak.png || bad "docs/images/oak.png is not what examples/oak.cyr makes"
    for i in stone steel cloth; do
        (cyrius build examples/$i.cyr "$OUT/$i" > "$OUT/$i.log" 2>&1 && "$OUT/$i" build "$d/new" --png --set size=512 > /dev/null \
            && "$OUT/$i" check --set size=256 > "$d/$i.told") &
    done
    wait
    for i in stone steel cloth; do
        cmp "$d/new/$i-color.png" docs/images/$i.png || bad "docs/images/$i.png is not what examples/$i.cyr makes"
        [ "$(cat "$d/$i.told")" = "$i: 0 problems" ] || { cat "$d/$i.told"; bad "$i has a seam"; }
    done
    # At the ends of their parameters as well, and the same from one process as from several.
    for i in "stone --set stones=2 --set joint=0.1 --set depth=0.1" "stone --set stones=30 --set uneven=0 --set joint=0" \
        "steel --set plates=1 --set rust=1 --set worn=1 --set scratched=1" "steel --set plates=12 --set depth=0" \
        "cloth --set ribs=1 --set over=1" "cloth --set ribs=60 --set over=8 --set under=8"; do
        # shellcheck disable=SC2086 # the options are words
        set -- $i
        "$OUT/$1" check --set size=128 "${@:2}" | grep -q ": 0 problems" || bad "a seam: $i"
    done
    "$OUT/steel" build "$d/one" --set size=64 --jobs 1 > /dev/null && "$OUT/steel" build "$d/many" --set size=64 --jobs 7 > /dev/null
    for i in color normal orm; do cmp "$d/one/steel-$i.ktx2" "$d/many/steel-$i.ktx2" || bad "steel is another one with seven processes"; done
    rm -r "$d/one" "$d/many"
    echo "the examples draw the pictures in docs/images, and none has a seam"
    # The oak and the cloth of katachi's stool, as its examples/textures/README.md makes them.
    "$OUT/oak" build "$d/stool" --png --set size=512 --set rings=22 > /dev/null || bad "the stool's oak"
    "$OUT/cloth" build "$d/stool" --png --set size=256 --set ribs=6 > /dev/null || bad "the stool's cloth"
    (cd "$d/stool" && sha256sum --check --quiet -) < tests/golden/stool.sha256 || bad "katachi's stool would get another oak or cloth"
    "$OUT/oak" check --set size=256 > "$d/told" && [ "$(cat "$d/told")" = "oak: 0 problems" ] || bad "oak has a seam"
    "$OUT/oak" build "$d/one" --set size=64 --jobs 1 > /dev/null && "$OUT/oak" build "$d/many/" --set size=64 --jobs 7 > /dev/null \
        && diff -r "$d/one" "$d/many" || bad "oak is another one with seven processes"
    [ "$(find "$d/one" -name 'oak-*.ktx2' | wc -l)" -eq 3 ] || bad "oak's three files"
    "$OUT/oak" build "$d/two" --set size=64 --set seed=2 > /dev/null && ! cmp -s "$d/one/oak-color.ktx2" "$d/two/oak-color.ktx2" \
        || bad "another seed is no other oak"
    "$OUT/oak" build "$d/one" --set size=66 > /dev/null 2>&1
    [ $? -eq 1 ] || bad "a size that is no multiple of 4"
    # Everything in one build: a painted image, a pack and the oak. Another number of rings makes only the oak again.
    mkdir -p "$d/all/art" "$d/all/bin"
    cp tests/images/plain.jpg "$d/all/art/wall.jpg"
    cp tests/images/ramp.png "$d/all/art/steel-rough.png"
    cp "$OUT/oak" "$d/all/bin/oak"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' '[[pack]]' 'file = "*-orm"' \
        'roughness = "*-rough.png"' 'metalness = 1' '[[texture]]' 'file = "wood/board"' 'program = "bin/oak"' \
        'set = { size = 64, rings = 4 }' > "$d/all/hada.cyml"
    (cd "$d/all" && ../../hada build) > "$d/told" 2>&1
    [ $? -eq 1 ] && [ ! -e "$d/all/made" ] && [ "$(cat "$d/told")" = "hada: bin/oak: the rules want to start this program: \
--programs allows it" ] || { cat "$d/told"; bad "a program that nobody has allowed"; }
    (cd "$d/all" && ../../hada build --programs) > "$d/told" || { cat "$d/told"; bad "a build with a program"; }
    [ "$(sed 's/, [0-9]* bytes//' "$d/told" | tr '\n' '|')" = "made/steel-orm.ktx2: 16 x 8, 5 levels, BC7|made/wall.ktx2: \
16 x 16, 5 levels, BC7|made/wood/board-color.ktx2: 64 x 64, 7 levels, BC7|made/wood/board-normal.ktx2: 64 x 64, 7 levels, BC5|\
made/wood/board-orm.ktx2: 64 x 64, 7 levels, BC7|5 files made|" ] || { cat "$d/told"; bad "what a build says of a program"; }
    "$OUT/oak" build "$d/four" --set size=64 --set rings=4 > /dev/null
    for i in color normal orm; do cmp "$d/four/oak-$i.ktx2" "$d/all/made/wood/board-$i.ktx2" || bad "build has another oak"; done
    [ "$(find "$d/all/made" | wc -l)" -eq 8 ] || { find "$d/all/made"; bad "a program leaves something behind"; }
    "$hada" build "$d/all/hada.cyml" --programs | grep -qx "0 files made, 5 unchanged" || bad "an oak without a change"
    sed -i 's/rings = 4/rings = 5/' "$d/all/hada.cyml"
    "$hada" build "$d/all/hada.cyml" --programs > "$d/told"
    [ "$(tail -1 "$d/told")" = "3 files made, 2 unchanged" ] && [ "$(grep -c wood/board- "$d/told")" -eq 3 ] \
        || { cat "$d/told"; bad "another number of rings"; }
    echo >> "$d/all/bin/oak"
    "$hada" build "$d/all/hada.cyml" --programs | tail -1 | grep -qx "3 files made, 2 unchanged" || bad "another program"
    sed -i 's/rings = 5/rings = 900/' "$d/all/hada.cyml"
    "$hada" build "$d/all/hada.cyml" --programs > "$d/told" 2>&1
    [ $? -eq 1 ] && grep -q "bin/oak: the program can't be started, or it failed" "$d/told" \
        && grep -q "^    oak: rings=900: the value lies outside" "$d/told" && [ "$(tail -1 "$d/told")" = "0 files made, 2 unchanged, 3 failed" ] \
        || { cat "$d/told"; bad "a program that fails"; }
    "$hada" build "$d/all/hada.cyml" --programs --json | python3 -c 'import json, sys
r = json.load(sys.stdin)
f = r["files"][2]
assert r["failed"] == 3 and f["program"].endswith("bin/oak") and f["said"].startswith("oak: rings=900") and "image" not in f, r' \
        || bad "a program in the report"
    "$hada" check "$d/all/hada.cyml" | tail -1 | grep -q "^2 images, " || bad "check, of rules with a program"
    # One that would leave a trace, whatever it is started with.
    printf '#!/bin/sh\ntouch "%s"\n' "$PWD/$d/trace" > "$d/all/bin/oak"
    for i in "build $d/all/hada.cyml" "build $d/all/hada.cyml --again --prune --json" "check $d/all/hada.cyml"; do
        # shellcheck disable=SC2086 # the options are words
        "$hada" $i > /dev/null 2>&1
        [ ! -e "$d/trace" ] || bad "a program was started without being allowed: $i"
    done
    "$hada" build "$d/all/hada.cyml" --programs > /dev/null 2>&1
    [ $? -eq 1 ] && [ -e "$d/trace" ] || bad "...or not started when it was"
    rm "$d/all/bin/oak"
    "$hada" build "$d/all/hada.cyml" --programs 2>&1 | grep -q "bin/oak: the file can't be read" || bad "a program that isn't there"
    echo "one build makes images, packs and the oak, starts no program unasked, and another oak changes only the oak"
    # A build from another program, as the guide shows it.
    python3 - docs/guides/a-whole-folder.md "$OUT/other.cyr" <<'PY' || bad "the build in the guide"
import re, sys
code, = [c for c in re.findall(r"^```cyrius\n(.*?)^```$", open(sys.argv[1]).read(), re.S | re.M) if "hada_build_start" in c]
open(sys.argv[2], "w").write(code)
PY
    cyrius build "$OUT/other.cyr" "$OUT/other" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building the guide's build"; }
    mkdir -p "$d/other/art"
    cp tests/images/ramp.png "$d/other/art/a.png"
    cp tests/images/make.py "$d/other/art/b.png"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' > "$d/other/hada.cyml"
    (cd "$d/other" && ../../other) > "$d/told"
    [ $? -eq 1 ] && [ "$(grep -v ' of ' "$d/told" | tr '\n' '|')" = "made/a.ktx2 was made|art/b.png: this is not a PNG, JPEG, BMP or \
GIF, or a sort that is not supported|" ] || { cat "$d/told"; bad "the guide's build"; }
    cmp "$d/one.ktx2" "$d/other/made/a.ktx2" || bad "the guide's build makes another file"
    # The guide's program that goes on building while it runs, with an image that changes in the meantime.
    python3 - docs/guides/a-whole-folder.md "$OUT/live.cyr" <<'PY' || bad "the build in the guide that follows"
import re, sys
code, = [c for c in re.findall(r"^```cyrius\n(.*?)^```$", open(sys.argv[1]).read(), re.S | re.M) if "hada_build_follow" in c]
open(sys.argv[2], "w").write(code)
PY
    cyrius build "$OUT/live.cyr" "$OUT/live" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building the guide's program that follows"; }
    rm -r "$d/other/made" "$d/other/art/b.png"
    cp tests/images/ramp.png "$d/other/art/c.png"
    (cd "$d/other" && exec ../../live) > "$d/live" &
    live=$!
    told() { for i in $(seq 200); do [ "$(grep -c "$1" "$d/live")" -lt "$2" ] || return 0; sleep 0.1; done; return 1; }
    told 'made/c.ktx2 is to be loaded' 1 || { kill $live; bad "what the guide's program builds first"; }
    cp tests/images/plain.jpg "$d/other/art/a.png"
    told 'made/a.ktx2 is to be loaded' 2 || { kill $live; bad "an image that changes while the guide's program runs"; }
    kill $live
    [ "$(wc -l < "$d/live")" -eq 3 ] || { cat "$d/live"; bad "the guide's program loads what has not changed"; }
    echo "another program builds a folder, as the guide shows it, and goes on when an image changes"
    # The library from a program: the pieces of its guide are one, which writes what the command writes. And the lines in the README.
    rm -rf "$d/from"
    mkdir -p "$d/from"
    python3 - docs/guides/from-a-program.md README.md "$OUT/from.cyr" "$OUT/readme.cyr" <<'PY' || bad "the code about the library"
import re, sys
code = [re.findall(r"^```cyrius\n(.*?)^```$", open(f).read(), re.S | re.M) for f in sys.argv[1:3]]
open(sys.argv[3], "w").write("\n".join(code[0]))
lines, = code[1]
open(sys.argv[4], "w").write('include "src/lib.cyr"\nfn main(): i64 {\nalloc_init();\n' + lines + "return bad;\n}\nvar r = main();\nsys_exit_group(r);\n")
PY
    for i in from readme; do
        cyrius build "$OUT/$i.cyr" "$OUT/$i" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building the code of $i"; }
        ! warnings "$hada.log" | head -5 | grep . || bad "warnings in the code of $i"
    done
    for i in rough a oak; do cp tests/images/ramp.png "$d/from/$i.png"; done
    cp tests/images/plain.jpg "$d/from/b.jpg"
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' '[[rule]]' 'match = "*-orm.png"' 'kind = "orm"' > "$d/from/hada.cyml"
    sed 's/"orm"$/"omr"/' "$d/from/hada.cyml" > "$d/from/wrong.cyml"
    (cd "$d/from" && ../../from > told && ../../readme && ../../hada pack p.ktx2 --roughness rough.png --metalness 0.5 \
        && ../../hada atlas s.ktx2 a.png b.jpg --kind color) > /dev/null || { cat "$d/from/told"; bad "the code about the library"; }
    [ "$(tr '\n' '|' < "$d/from/told")" = "b is 16 texels wide|it is partly transparent, which this kind ignores|it doesn't look like a normal map|\
the rules say orm|rule 2: it has to be \"color\", \"normal\", \"orm\", \"height\" or \"mask\"|" ] || { cat "$d/from/told"; bad "what the guide's program says"; }
    for i in "orm.ktx2 p.ktx2" "sheet.ktx2 s.ktx2" "sheet.json s.json" "oak.ktx2 ../one.ktx2"; do
        cmp "$d/from/${i% *}" "$d/from/${i#* }" || bad "the library and the command: $i"
    done
    echo "the library from a program, as its guide and the README show it, writes what the command writes"
    cyrius build tests/torn.cyr "$OUT/torn" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building torn"; }
    "$OUT/torn" params --json --set size=8 | python3 -c '
import json, sys
p = json.load(sys.stdin)["parameters"]
assert [a["name"] for a in p] == ["size", "seed", "fault"], p
assert p[0]["value"] == 8 and p[0]["default"] == 1024 and p[0]["kind"] == "whole" and p[2]["max"] == 3, p
assert p[2]["help"].startswith("1 has a \"seam\", 2 reads"), p' || bad "params as JSON"
    "$OUT/torn" params | grep -q '^fault = 0  (0 to 3)  1 has a "seam"' || bad "params"
    "$OUT/torn" check --set size=64 --set fault=1 > "$d/told"
    [ $? -eq 1 ] && grep -q "^torn-color: seam-sides: " "$d/told" || { cat "$d/told"; bad "a texture with a seam"; }
    "$OUT/torn" check --set fault=2 2>&1 > /dev/null | grep -q "^torn: colour: there is no parameter" || bad "one never declared"
    "$OUT/torn" build "$d/torn" --set fault=3 2>&1 > /dev/null | grep -q "^torn: the texture: the depth" || bad "one too deep"
    [ ! -e "$d/torn" ] || bad "a folder for a texture that failed"
    for i in "" "draw" "params --png" "params x" "check --json" "build" "build a b" "build a --png --effort best" "build a --jobs" \
        "build a --set" "build a --set size" "build a --set size=9000" "build a --set fault=1.5" "build a --format bc1" "check --jobs 2"; do
        # shellcheck disable=SC2086 # the options are words
        (cd "$d" && "../torn" $i > /dev/null 2>&1)
        [ $? -eq 2 ] || bad "a wrong command line of a texture: $i"
    done
    # The wall in the guide, as it stands there.
    # Then with its second function for the heights, and the lines that call it.
    python3 - docs/guides/writing-a-texture.md "$OUT/wall.cyr" "$OUT/worn.cyr" <<'PY' || bad "the code in the guide"
import re, sys
whole, worn, calls = re.findall(r"^```cyrius\n(.*?)^```$", open(sys.argv[1]).read(), re.S | re.M)
open(sys.argv[2], "w").write(whole)
start, end = whole.index("fn texel("), whole.index("fn build(")
other = whole[:start] + worn + "\n" + whole[end:]
at = other.index("    m.depth = 0.01;")
open(sys.argv[3], "w").write(other[:at] + calls + other[other.index("}", at):])
PY
    for i in wall worn; do
        cyrius build "$OUT/$i.cyr" "$OUT/$i" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building the $i.cyr of the guide"; }
        "$OUT/$i" check --set size=256 > "$d/told" || { cat "$d/told"; bad "the $i.cyr of the guide"; }
    done
    # The oak inside another program, as its guide shows it: the oak of the stool once more.
    sed -n '/^```cyrius$/,/^```$/p; /^```$/q' docs/guides/in-another-program.md | sed '/^```/d' > "$OUT/inside.cyr"
    cyrius build "$OUT/inside.cyr" "$OUT/inside" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building the guide's program"; }
    ! warnings "$hada.log" | head -5 | grep . || bad "warnings in the guide's program"
    mkdir -p "$d/inside"
    (cd "$d/inside" && ../../inside) > "$d/told" || { cat "$d/told"; bad "the guide's program"; }
    [ "$(tr '\n' ' ' < "$d/told")" = "size seed rings wander pores dark depth " ] || { cat "$d/told"; bad "the oak's parameters"; }
    (cd "$d/inside" && grep oak-color.png | sha256sum --check --quiet -) < tests/golden/stool.sha256 || bad "another oak in memory"
    # And the function that a window calls for each picture: small maps, then those at full size.
    { sed -n '1,/^fn main/p' "$OUT/inside.cyr" | sed '$d'; sed -n '/^fn picture/,/^}$/p' docs/guides/in-another-program.md; cat <<'CYR'; } > "$OUT/window.cyr"

fn main(): i64 {
    alloc_init();
    var t: HadaTexture;
    if (oak_texture(&t) != HADA_ERR_NONE) { return 1; }
    while (hada_texture_busy(&t) == 1) {
        var wide = picture(&t);
        if (wide > 0) { print_num(wide); println(""); }
        sleep_ms(1);
    }
    hada_texture_drop(&t);
    return 0;
}

var r = main();
sys_exit_group(r);
CYR
    cyrius build "$OUT/window.cyr" "$OUT/window" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building the guide's window"; }
    [ "$("$OUT/window" | tr '\n' ' ')" = "256 1024 " ] || bad "the maps of the guide's window"
    echo "textures are made, checked and refused, the guides' work, in another program too, and the stool's oak and cloth are the same"
}

# The command for Windows, and folders for it with what Linux makes of them beside each.
command_pe_build() {
    local hada=$OUT/hada d=$OUT/command i
    cyrius build --win programs/hada.cyr "$hada.exe" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building hada.exe"; }
    "$hada" build "$d/game/hada.cyml" --again | tail -1 | grep -qx "4 files made" || bad "a folder for Windows"
    "$hada" build "$d/packs/hada.cyml" --again | tail -1 | grep -qx "2 files made" || bad "packs for Windows"
    for i in game packs; do mv "$d/$i/made" "$d/$i-linux"; done
    cyrius build --win examples/oak.cyr "$d/all/bin/oak.exe" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building oak.exe"; }
    sed -i 's/rings = 900/rings = 4/' "$d/all/hada.cyml"
    # Windows looks for bin/oak.exe beside hada.exe first. There lies another program, which must not be the one.
    mkdir -p "$OUT/bin"
    cp "$hada.exe" "$OUT/bin/oak.exe"
    mkdir -p "$d/out/game/art"
    cp tests/images/ramp.png "$d/out/game/art/a.png"
    echo precious > "$d/out/mine.txt"
}

# What it does on Windows: the same files, the same state, and no way out of a folder.
command_pe_run() {
    local d=$OUT/command i
    windows() { tr -d '\r' | tail -1; }
    # shellcheck disable=SC2086 # nothing, or a command, here and below
    $WINE "./$OUT/hada.exe" convert tests/images/ramp.png "$d/win.ktx2" --kind color > /dev/null || bad "converting on Windows"
    cmp "$d/one.ktx2" "$d/win.ktx2" || bad "other bytes on Windows"
    $WINE "./$OUT/hada.exe" check tests/images --kind color | windows | grep -qx "5 images, 2 problems" || bad "check on Windows"
    for i in game packs all out/game; do rm -rf "${d:?}/${i:?}/made"; done          # from the last time
    (cd "$d/game" && $WINE ../../hada.exe build) | windows | grep -qx "4 files made" || bad "build on Windows"
    (cd "$d/packs" && $WINE ../../hada.exe build) | windows | grep -qx "2 files made" || bad "packs on Windows"
    # Every file, and the state, so that what Windows has made isn't made again on Linux.
    for i in game packs; do diff -r "$d/$i-linux" "$d/$i/made" || bad "$i: Windows makes other files than Linux"; done
    (cd "$d" && $WINE ../hada.exe build 'game\hada.cyml') | windows | grep -qx "0 files made, 4 unchanged" || bad "rules in a path with \\"
    (cd "$d/all" && $WINE ../../hada.exe build --programs) | windows | grep -qx "5 files made" || bad "a program on Windows"
    for i in color normal orm; do cmp "$d/four/oak-$i.ktx2" "$d/all/made/wood/board-$i.ktx2" || bad "another oak on Windows"; done
    # Windows knows \ between folders as well. No name in rules or in a state may lead out of the folder by it.
    printf '%s\n' 'from = "art"' 'to = "made"' '[[atlas]]' "file = '..\\..\\outside'" 'match = "*"' 'kind = "color"' > "$d/out/game/hada.cyml"
    (cd "$d/out/game" && $WINE ../../../hada.exe build 2>&1) | grep -q "atlas 1: file: it has to be a name that stays" \
        || bad "a name that leads out of the folder on Windows"
    for i in '..\outside' '../outside' 'made\..\..\outside' 'C:/outside' 'C:\outside'; do
        printf '%s\n' "from = 'art'" "to = '$i'" '[[rule]]' 'match = "*"' 'kind = "color"' > "$d/out/game/hada.cyml"
        (cd "$d/out/game" && $WINE ../../../hada.exe build 2>&1) | grep -q "outside: the files would leave the folder" \
            || bad "files that go to $i on Windows"
    done
    printf '%s\n' 'from = "art"' 'to = "made"' '[[rule]]' 'match = "*"' 'kind = "color"' > "$d/out/game/hada.cyml"
    i=$(sha256sum < "$d/out/mine.txt" | cut -c1-64)
    mkdir -p "$d/out/game/made"
    printf 'hada.state 1\n%s %s ..\\..\\mine.txt\n' "$i" "$i" > "$d/out/game/made/hada.state"
    (cd "$d/out/game" && $WINE ../../../hada.exe build --prune) > /dev/null 2>&1
    [ -e "$d/out/mine.txt" ] && [ "$(find "$d/out" -name 'outside*' | wc -l)" -eq 0 ] && [ -e "$d/out/game/made/a.ktx2" ] \
        || bad "--prune follows a state out of the folder on Windows"
    echo "the same bytes from hada.exe, and no name leads it out of its folder"
}

# The same files on a graphics card, and once broken on purpose: it has to notice the twelve that are large enough.
part_load() {
    local r
    if [ ! -f "${MABDA:-../mabda}/deps/wgpu-native/lib/libwgpu_native.a" ]; then skip "mabda with wgpu-native"; return; fi
    sh scripts/build-load.sh > "$OUT/load.log" 2>&1 || { tail -5 "$OUT/load.log"; bad "building the loader"; }
    ./build/hada-load > "$OUT/load.told" 2> "$OUT/load.err"
    r=$?
    [ $r -ne 77 ] || { skip "graphics card or software driver"; return; }
    [ $r -eq 0 ] || { cat "$OUT/load.told"; tail -5 "$OUT/load.err"; bad "loading the files"; }
    grep -qx "the oak was made in the meantime" "$OUT/load.told" || { cat "$OUT/load.told"; bad "a texture beside the graphics card"; }
    ./build/hada-load broken > "$OUT/broken.told" 2> /dev/null
    [ "$(grep -c 'mean square' "$OUT/broken.told")" -eq 12 ] || { cat "$OUT/broken.told"; bad "a file that lies about sRGB"; }
    echo "$(grep -c levels "$OUT/load.told") files loaded and drawn as they went in, 12 that lie about sRGB noticed, and a texture made in the meantime"
}

# A game that prepares its images by kiran's list of steps: the manifest and the program in the guide, as a project of its
# own. It takes kiran by its tag, and hada from here.
part_engine() {
    local hada=$OUT/hada-engine d=$OUT/engine name flag how exe i
    ! here || engine_here
    for name in $TARGETS; do
        flag="" how="" exe=build/game-$name
        case $name in
            aarch64) can "$QEMU" || continue
                flag=$ARM how=$QEMU ;;
            pe) flag=--win how=$WINE exe=$exe.exe ;;
        esac
        if here; then
            # shellcheck disable=SC2086 # nothing, or one word
            (cd "$d" && cyrius build $flag game.cyr "$exe") > "$d/$name.log" 2>&1 || { tail -5 "$d/$name.log"; bad "building the game on $name"; }
            # With kiran's the tables come to 158 KB.
            ! warnings "$d/$name.log" | grep -v 'large static data (15[0-9]\{4\} bytes)' | head -5 | grep . || bad "warnings in the game on $name"
        fi
        if [ "$name" = pe ]; then
            pe_run || continue
            wine_ready engine
        fi
        rm -f "${d:?}"/*.ktx2
        # shellcheck disable=SC2086 # nothing, or a command
        (cd "$d" && $how "./$exe") | tr -d '\r' > "$d/told"
        [ "$(tr '\n' '|' < "$d/told")" = "wall.ktx2: BC7|wall-normal.ktx2: BC7|wall-orm.ktx2: BC7|" ] || { cat "$d/told"; bad "what the game says on $name"; }
        for i in wall wall-normal wall-orm; do cmp "$d/$i.ktx2" "$d/build/$i.ktx2" || bad "the game's $i.ktx2 on $name"; done
        echo "a game with kiran's list of steps makes the files of hada convert on $name"
    done
}
# The project, and the files that it has to make.
engine_here() {
    rm -rf "$d"
    mkdir -p "$d/build"
    python3 - docs/guides/in-an-engine.md "$d" "$(sed -n 's/^cyrius = "\(.*\)"$/\1/p' cyrius.cyml)" <<'PY' || bad "the code in the guide"
import re, sys
guide = open(sys.argv[1]).read()
manifest, = re.findall(r"^```toml\n(.*?)^```$", guide, re.S | re.M)
manifest, n = re.subn(r'(\[deps\.hada\]\n)git = .*\ntag = .*\n', r'\1path = "../../.."\n', manifest)
assert n == 1
head = f'[package]\nname = "game"\nversion = "0.0.0"\ncyrius = "{sys.argv[3]}"\n\n[build]\nentry = "game.cyr"\noutput = "build/game"\n\n'
open(sys.argv[2] + "/cyrius.cyml", "w").write(head + manifest)
open(sys.argv[2] + "/game.cyr", "w").write("\n".join(re.findall(r"^```cyrius\n(.*?)^```$", guide, re.S | re.M)))
PY
    cyrius build programs/hada.cyr "$hada" > "$hada.log" 2>&1 || { tail -5 "$hada.log"; bad "building hada"; }
    # One part after the other, as in scripts/engine.sh: two that clone a release into cyrius' cache at once break it.
    i=$PWD/$OUT/releases.lock
    (cd "$d" && flock "$i" cyrius deps) > "$d/deps.log" 2>&1 || { tail -5 "$d/deps.log"; bad "taking kiran by its tag"; }
    for i in color:wall normal:wall-normal orm:wall-orm; do
        cp tests/images/ramp.png "$d/${i#*:}.png"
        "$hada" convert tests/images/ramp.png "$d/build/${i#*:}.ktx2" --kind "${i%:*}" --format bc7 > /dev/null || bad "converting $i"
    done
}
# The same files in kiran itself, with the changes that hada asks it and soorat for: scripts/engine.sh.
part_shelf() {
    local targets="" halves=$PE
    if on elf; then targets=elf; fi
    if on aarch64; then if can "$QEMU"; then targets="$targets aarch64"; fi; fi
    if on pe; then
        targets="$targets pe"
        if pe_run; then wine_ready shelf; else halves=build; fi
    fi
    [ -n "$targets" ] || return 0
    TARGETS=$targets PE=$halves QEMU=$QEMU ARM=$ARM WINE=$WINE bash scripts/engine.sh shelf || bad "kiran's shelf"
}
# The command for each platform, as a release has it. Where its programs can run, it has to write the file that the command
# for this machine writes; a release only builds them, as CI has run them.
part_tools() {
    local at name exe flag how
    at=build/release/hada-$(tr -d '[:space:]' < VERSION)
    if here; then
        rm -rf build/release
        mkdir -p build/release
        cyrius build programs/hada.cyr "$OUT/hada-here" > "$OUT/tools.log" 2>&1 || { tail -5 "$OUT/tools.log"; bad "building hada"; }
        "$OUT/hada-here" convert tests/images/ramp.png "$OUT/here.ktx2" --kind color > /dev/null || bad "converting an image"
    fi
    for name in $TARGETS; do
        case $name in
            elf) flag="" how="" exe=$at-x86_64-linux ;;
            aarch64) flag=$ARM how=$QEMU exe=$at-aarch64-linux ;;
            pe) flag=--win how=$WINE exe=$at-x86_64-windows.exe ;;
        esac
        if here; then
            # shellcheck disable=SC2086 # nothing, or one word
            cyrius build $flag programs/hada.cyr "$exe" > "$OUT/tools.log" 2>&1 || { tail -5 "$OUT/tools.log"; bad "building ${exe#*/*/}"; }
            ! warnings "$OUT/tools.log" | head -5 | grep . || bad "warnings in ${exe#*/*/}"
            chmod +x "$exe"
        fi
        if { [ "$name" = pe ] && [ "$PE" = build ]; } || { [ -n "$how" ] && ! have "$how"; }; then
            echo "${exe#*/*/} is built, and not run here"
            continue
        fi
        [ $name != pe ] || wine_ready tools
        [ "$($how "./$exe" version | tr -d '\r')" = "hada $(tr -d '[:space:]' < VERSION)" ] || bad "what ${exe#*/*/} says of itself"
        rm -f "$OUT/there.ktx2"
        $how "./$exe" convert tests/images/ramp.png "$OUT/there.ktx2" --kind color > /dev/null || bad "running ${exe#*/*/}"
        cmp "$OUT/here.ktx2" "$OUT/there.ktx2" || bad "${exe#*/*/} writes other bytes"
        echo "${exe#*/*/} converts an image as it should"
    done
}
part_scene() {
    local r
    if [ ! -f "${MABDA:-../mabda}/deps/wgpu-native/lib/libwgpu_native.a" ]; then skip "mabda with wgpu-native"; return; fi
    bash scripts/engine.sh scene
    r=$?
    [ $r -ne 77 ] || { skip "graphics card or software driver"; return; }
    [ $r -eq 0 ] || bad "a scene in kiran"
}
part_fuzz() {
    cyrius fuzz --poison tests > "$OUT/fuzz.log" 2>&1 || { tail -5 "$OUT/fuzz.log"; bad "fuzzing"; }
    grep -oE 'fuzz: [0-9].*' "$OUT/fuzz.log" | sed 's/fuzz: //'
}

if [ "${1:-}" = golden ]; then
    digests elf "" > tests/golden/files.sha256 || exit 1
    cat tests/golden/files.sha256
    exit 0
fi

PARTS=("$@")
[ $# -gt 0 ] || PARTS=(hygiene elf aarch64 pe bytes command engine shelf tools fuzz load scene)
! here || cyrius deps > "$OUT/resolve.log" 2>&1 || { tail -5 "$OUT/resolve.log"; exit 1; }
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
