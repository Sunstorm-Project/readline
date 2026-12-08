#!/bin/sh
# readline/test.sh — runs on the Solaris 7 VM after pkgadd of SSTread.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB=${SST_PREFIX}/lib/libreadline.so
HIST=${SST_PREFIX}/lib/libhistory.so
HEADER=${SST_PREFIX}/include/readline/readline.h

[ -f "$LIB"    ] || { echo "FAIL: $LIB not found"; exit 1; }
[ -f "$HIST"   ] || { echo "FAIL: $HIST not found"; exit 1; }
[ -f "$HEADER" ] || { echo "FAIL: $HEADER not found"; exit 1; }

file "$LIB"  | grep -qi sparc \
    || { echo "FAIL: $LIB is not SPARC ELF"; exit 1; }
file "$HIST" | grep -qi sparc \
    || { echo "FAIL: $HIST is not SPARC ELF"; exit 1; }

# Common functions that bash and similar programs link against.
# Use nm if available, fall back to strings grep.
inspect() {
    if command -v nm >/dev/null 2>&1; then
        nm -D "$1" 2>/dev/null || nm "$1" 2>/dev/null
    elif [ -x ${SST_PREFIX}/bin/nm ]; then
        ${SST_PREFIX}/bin/nm "$1" 2>/dev/null
    else
        strings "$1"
    fi
}

for sym in readline rl_bind_key rl_line_buffer rl_point; do
    if ! inspect "$LIB" | grep -q "$sym"; then
        echo "FAIL: libreadline.so missing symbol $sym"
        exit 1
    fi
done

for sym in add_history read_history write_history; do
    if ! inspect "$HIST" | grep -q "$sym"; then
        echo "FAIL: libhistory.so missing symbol $sym"
        exit 1
    fi
done

echo "PASS: readline library + header smoke test"
