#!/bin/sh
# build-load.sh — builds tests/gpu/load.cyr into build/hada-load. Only the gate needs it; hada itself needs no graphics card.
#
# A program that uses the GPU is linked from an object that cycc makes, mabda's C launcher and its static wgpu-native. The
# last two come from a checkout of mabda at the version cyrius.cyml pins: $MABDA, or the one beside this repository. Get
# wgpu-native into it once with `sh deps/fetch-wgpu.sh` there. Needs cyrius, gcc, objcopy and git, on x86_64 Linux.
set -eu
cd "$(dirname "$0")/.."
MABDA=${MABDA:-../mabda}
WGPU=$MABDA/deps/wgpu-native
OUT=build/load
TAG=$(sed -n '/^\[deps.mabda\]/,/^$/s/^tag = "\(.*\)"/\1/p' cyrius.cyml)
[ -f "$WGPU/lib/libwgpu_native.a" ] || {
    echo "build-load.sh: no $WGPU/lib/libwgpu_native.a: check out mabda there and run its deps/fetch-wgpu.sh" >&2
    exit 2
}
mkdir -p "$OUT"
if [ ! -f "$OUT/launcher-$TAG.o" ]; then
    git -C "$MABDA" show "$TAG:deps/wgpu_main.c" > "$OUT/launcher.c"
    gcc -O2 -c "$OUT/launcher.c" -I"$MABDA/deps" -I"$WGPU/include" -o "$OUT/launcher-$TAG.o"
fi
{
    echo "object;"
    for l in string fmt alloc vec str syscalls io args math ganita tagged result freelist float_text sakshi fnptr bayan \
        mmap chrono hashmap thread_local thread process random heap sort fs sys sankoch-zlib chitra mabda ranga selah-core sigil-sha; do echo "include \"lib/$l.cyr\""; done
    echo 'include "tests/gpu/load.cyr"'
} > "$OUT/unit.cyr"
cycc < "$OUT/unit.cyr" > "$OUT/load.o" 2> "$OUT/cycc.log" || { cat "$OUT/cycc.log" >&2; exit 1; }
# The standard library's functions that C has too must not replace C's.
objcopy -L memcpy -L memset -L memchr -L strlen -L strchr -L strstr -L memeq -L atoi -L print_num -L println "$OUT/load.o"
gcc "$OUT/launcher-$TAG.o" "$OUT/load.o" "$WGPU/lib/libwgpu_native.a" -lpthread -ldl -lm -o build/hada-load
