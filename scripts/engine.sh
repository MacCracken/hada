#!/usr/bin/env bash
# engine.sh — hada's files in a scene of kiran's, and what changes while it runs. It is tried with the releases of kiran and
# soorat that are named here and with the changes that hada asks for (docs/development/requests). Once those are released the
# patches go, and nothing else.
#
#   bash scripts/engine.sh shelf    # kiran's shelf alone, on three targets
#   bash scripts/engine.sh scene    # the scene, on a graphics card or Mesa's software driver. Exit 77: there is none
#
# Both take the releases by their tags, once from GitHub. The scene is linked with what scripts/build-load.sh names.
set -u
cd "$(dirname "$0")/.." || exit 2
ROOT=$PWD PART=${1:-} OUT=build/gates
# How programs for other platforms are made and run, and which half of it: see scripts/gates.sh.
PE=${PE:-build run} QEMU=${QEMU-qemu-aarch64} ARM=${ARM---aarch64} WINE=${WINE-wine}
MABDA=$(cd "${MABDA:-../mabda}" 2> /dev/null && pwd)
bad() { echo "engine.sh: $*"; exit 1; }
case $PART in shelf | scene) ;; *) sed -n '2,10s/^# \{0,1\}//p' "$0"; exit 2 ;; esac
D=$OUT/$PART

# Runs the program that is made of tests/engine/again.cyr: again <platform>
again() {
    local how="" exe=build/again-$1 said
    case $1 in
        aarch64) how=$QEMU ;;
        pe) how=$WINE exe=$exe.exe ;;
    esac
    # shellcheck disable=SC2086 # nothing, or a command
    said=$(cd run && $how "../$exe" | tr -d '\r')
    [ "$said" = "pictures are read again, and KTX2 files are pictures" ] || { echo "$said"; bad "kiran's shelf on $1"; }
    echo "$said on $1"
}
if [ "$PE" = run ] && [ "$PART" = shelf ]; then      # on Windows, with the folder of a Linux machine
    cd "$D" || bad "no $D"
    again pe
    exit 0
fi
rm -rf "$D"
mkdir -p "$D/build" "$D/run/art"

# A project that takes all of it by tag, as a game does.
HISAB=3.6.2 KIRAN=2.0.0 SOORAT=2.4.1
cat > "$D/cyrius.cyml" <<CYML
[package]
name = "scene"
version = "0.0.0"
cyrius = "$(sed -n 's/^cyrius = "\(.*\)"$/\1/p' cyrius.cyml)"

[deps]
stdlib = ["syscalls", "string", "fmt", "alloc", "vec", "str", "io", "args", "fnptr", "result", "math", "mmap", "dynlib", "sakshi", "chrono", "thread_local"]

[deps.hisab]
git = "https://github.com/MacCracken/hisab.git"
tag = "$HISAB"
modules = ["dist/hisab.cyr"]

[deps.soorat]
git = "https://github.com/MacCracken/soorat.git"
tag = "$SOORAT"
modules = ["dist/soorat-gltf.cyr", "dist/soorat-gpu-gltf.cyr"]

[deps.kiran]
git = "https://github.com/MacCracken/kiran.git"
tag = "$KIRAN"
modules = ["dist/kiran.cyr", "dist/kiran-models.cyr", "dist/kiran-rendering.cyr"]

[deps.hada]
path = "../../.."
modules = ["dist/hada.cyr"]
CYML
# One after the other, and after the gate's part `engine`: two that clone a release into cyrius' cache at once break it.
(cd "$D" && flock "$ROOT/$OUT/releases.lock" cyrius deps) > "$D/deps.log" 2>&1 || { tail -5 "$D/deps.log"; bad "taking kiran and soorat by their tags"; }

# The changes, in the sources and then in the bundles, which hold the sources word for word.
mkdir -p "$D/from/kiran" "$D/from/soorat"
cp -r ~/.cyrius/deps/kiran/$KIRAN/src "$D/from/kiran/"
cp -r ~/.cyrius/deps/soorat/$SOORAT/{src,shaders} "$D/from/soorat/"
cp -r "$D/from" "$D/to"
for i in kiran-$KIRAN-again kiran-$KIRAN-ktx2 soorat-$SOORAT-ktx2; do
    patch -s -p1 -d "$D/to/${i%%-*}" < "docs/development/requests/$i.patch" || bad "$i.patch doesn't fit"
done
python3 - "$D" <<'PY' || bad "a bundle that isn't made of its sources"
import glob, os, re, sys
top = sys.argv[1]
lib = {p: open(p, encoding="utf-8").read() for p in glob.glob(f"{top}/lib/kiran*.cyr") + glob.glob(f"{top}/lib/soorat*.cyr")}
def both(name):
    return (open(f"{top}/{d}/{name}", encoding="utf-8").read() for d in ("from", "to"))
for name in ("assets", "shelf", "stage", "card"):
    old, new = both(f"kiran/src/{name}.cyr")
    assert old != new and sum(old.strip() in t for t in lib.values()) == 1, name
    lib = {p: t.replace(old.strip(), new.strip()) for p, t in lib.items()}
for name in ("texture", "model_pipeline"):
    old, new = both(f"soorat/src/{name}.cyr")
    assert old != new and sum(old.strip() in t for t in lib.values()) == 1, name
    lib = {p: t.replace(old.strip(), new.strip()) for p, t in lib.items()}
# The shader is a text in the bundle, with its length behind it.
def text(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\x0a")
old, new = both("soorat/shaders/model.wgsl")
plain = lambda s: "".join(c if ord(c) < 128 else "".join(f"\\x{b:02x}" for b in c.encode()) for c in text(s))
assert old != new and sum(plain(old) in t for t in lib.values()) == 1, "model.wgsl"
size = lambda s: f"fn SR_WGSL_MODEL_len(): i64 {{ return {len(s.encode())}; }}"
lib = {p: t.replace(plain(old), plain(new)).replace(size(old), size(new)) for p, t in lib.items()}
for p, t in lib.items():
    open(p, "w", encoding="utf-8").write(t)
# From here on the project has no releases but these files, or the next build would take the bundles from their tags again.
text = open(f"{top}/cyrius.cyml").read()
open(f"{top}/cyrius.cyml", "w").write(text[:text.index("[deps.hisab]")])
PY

cyrius build programs/hada.cyr "$D/build/hada" > "$D/hada.log" 2>&1 || { tail -5 "$D/hada.log"; bad "building hada"; }
HADA=$ROOT/$D/build/hada
cd "$D" || exit 2

if [ "$PART" = shelf ]; then
    # Two solid pictures and one with a hole, 16 by 16.
    python3 - run <<'PY'
import struct, sys, zlib
part = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
def png(name, texel):
    rows = b"".join(b"\0" + b"".join(bytes(texel(x, y)) for x in range(16)) for y in range(16))
    open(f"{sys.argv[1]}/{name}.png", "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", 16, 16, 8, 6, 0, 0, 0)) + part(b"IDAT", zlib.compress(rows)) + part(b"IEND", b""))
png("solid", lambda x, y: (90 + 9 * x, 40, 200 - 8 * y, 255))
png("other", lambda x, y: (20, 250 - 9 * x, 60 + 8 * y, 255))
png("clear", lambda x, y: (200, 90, 30, 255 if x > 3 or y > 3 else 0))
PY
    for i in solid clear; do "$HADA" convert run/$i.png run/$i.ktx2 --kind color > /dev/null || bad "converting $i.png"; done
    "$HADA" convert run/solid.png run/draft.ktx2 --kind color --effort draft > /dev/null || bad "a draft"
    cp "$ROOT/tests/engine/again.cyr" .
    for target in ${TARGETS:-elf aarch64 pe}; do
        flag="" exe=build/again-$target
        case $target in
            aarch64) flag=$ARM ;;
            pe) flag=--win exe=$exe.exe ;;
        esac
        # shellcheck disable=SC2086 # nothing, or one word
        cyrius build $flag again.cyr "$exe" > "build/$target.log" 2>&1 || { tail -5 "build/$target.log"; bad "building again.cyr on $target"; }
        [ "$target" != pe ] || [ "$PE" != build ] || continue
        again "$target"
    done
    exit 0
fi

# ── the scene ──
WGPU=$MABDA/deps/wgpu-native
TAG=$(sed -n '/^\[deps.mabda\]/,/^$/s/^tag = "\(.*\)"/\1/p' "$ROOT/cyrius.cyml")
[ -f "$WGPU/lib/libwgpu_native.a" ] || bad "no $WGPU/lib/libwgpu_native.a: run mabda's deps/fetch-wgpu.sh"
git -C "$MABDA" show "$TAG:deps/wgpu_main.c" > build/launcher.c || bad "mabda $TAG isn't in $MABDA"
gcc -O2 -c build/launcher.c -I"$MABDA/deps" -I"$WGPU/include" -o build/launcher.o || bad "mabda's launcher"
cp "$ROOT/tests/engine/wall.cyr" .
{
    echo "object;"
    for i in string fmt alloc vec str syscalls io args math ganita tagged result freelist float_text sakshi fnptr bayan \
        mmap dynlib chrono hashmap thread_local sync thread process random heap sort fs sys sigil-sha; do echo "include \"lib/$i.cyr\""; done
    echo 'include "wall.cyr"'
} > build/unit.cyr
cycc < build/unit.cyr > build/wall.o 2> build/wall.log || { grep -v '^note' build/wall.log | head; bad "building wall.cyr"; }
# The standard library's functions that C has too must not replace C's.
objcopy -L memcpy -L memset -L memchr -L strlen -L strchr -L strstr -L memeq -L atoi -L print_num -L println build/wall.o
gcc build/launcher.o build/wall.o "$WGPU/lib/libwgpu_native.a" -lpthread -ldl -lm -o build/wall > build/link.log 2>&1 \
    || { tail -5 build/link.log; bad "linking wall.cyr"; }

# The stone of the examples, and another one that takes its place later.
cyrius build "$ROOT/examples/stone.cyr" build/stone > build/stone.log 2>&1 || (cd "$ROOT" && cyrius build examples/stone.cyr "$D/build/stone" > "$D/build/stone.log" 2>&1) \
    || { tail -5 build/stone.log; bad "building the stone"; }
cd run || exit 2
../build/stone build art --png --set size=256 > /dev/null && ../build/stone build other --png --set size=256 --set seed=2 > /dev/null || bad "making the stone"
{
    printf '%s\n' 'from = "art"' 'to = "made"'
    for i in color normal orm; do printf '[[rule]]\nmatch = "*-%s.png"\nkind = "%s"\n' $i $i; done
} > hada.cyml
cp "$ROOT/tests/images/plain.jpg" sign.jpg
"$HADA" convert sign.jpg sign.ktx2 --kind color > /dev/null && "$HADA" build hada.cyml > build.log || bad "hada build"
# draw <name> <what the names of the three pictures begin with> <their ending> <the small picture>
draw() { ../build/wall "$2-color.$3" "$2-normal.$3" "$2-orm.$3" "$4" "$1.raw" > "$1.log" 2>&1; }
draw png art/stone png sign.jpg
code=$?
[ $code -ne 77 ] || exit 77
[ $code -eq 0 ] || { tail -3 png.log; bad "drawing the wall with PNG files"; }
draw ktx2 made/stone ktx2 sign.ktx2 || { tail -3 ktx2.log; bad "drawing the wall with KTX2 files"; }
../build/wall made/stone-color.ktx2 none made/stone-orm.ktx2 sign.ktx2 plain.raw > plain.log 2>&1 || bad "drawing the wall without normals"
# How far two frames are apart: the mean over the channels, in bytes, and the most.
python3 - <<'PY' || bad "the wall looks different"
def far(a, b):
    a, b = (open(f"{n}.raw", "rb").read() for n in (a, b))
    d = [abs(x - y) for i, (x, y) in enumerate(zip(a, b)) if i % 4 != 3]
    return sum(d) / len(d), max(d)
same, flat = far("png", "ktx2"), far("ktx2", "plain")
print("the wall with KTX2 files and with PNG files: %.2f apart on average, %d at most" % same)
print("the wall without its bumps: %.2f apart on average" % flat[0])
# 0.67 and 19, and 17.12 without bumps, on a Radeon; 0.74, 21 and 16.99 with Mesa's software driver.
assert same[0] < 1.5 and flat[0] > 10
PY

# An image that changes while the scene runs: hada inside the game, and then hada beside it. The frame has to be the very one
# that a new program draws of the new files.
game="" still=""
trap 'kill $game $still 2> /dev/null' EXIT           # none of them goes on when something is wrong
for how in follow poll; do
    rm -rf art made live.raw
    ../build/stone build art --png --set size=256 > /dev/null
    "$HADA" build hada.cyml > build.log
    ../build/wall $how live.raw > $how.log 2>&1 &
    game=$!
    frames() { for _ in $(seq 900); do [ "$(grep -c '^a frame$' $how.log)" -lt "$1" ] || return 0; sleep 0.1; done; return 1; }
    frames 1 || { kill $game; tail -3 $how.log; bad "the first frame, with $how"; }
    cp live.raw first.raw
    sleep 1                                          # until all is looked at once
    cp other/stone-color.png art/
    [ $how = follow ] || { sleep 0.1; "$HADA" build hada.cyml > build.log || bad "building again"; }
    frames 2 || { kill $game; tail -3 $how.log; bad "nothing new is shown, with $how"; }
    ../build/wall $how still.raw > /dev/null 2>&1 &
    still=$!
    for _ in $(seq 900); do [ -f still.raw ] && break; sleep 0.1; done
    kill $still $game 2> /dev/null
    wait 2> /dev/null
    ! cmp -s live.raw first.raw || bad "the frame stays as it was, with $how"
    cmp live.raw still.raw || bad "another frame than that of a new program, with $how"
    rm -f still.raw
done
echo "a changed image is seen while the scene runs, whether hada builds inside the game or beside it"
