#!/usr/bin/env bash
# Copy/verify Dolby blobs (1VII DAP/DMS + A15 C2/DSP) into proprietary/. Does not touch configs/.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../../.." && pwd)"
CHECK_ONLY=0
if [[ "${1:-}" == "--check" ]]; then
    CHECK_ONLY=1
    shift
fi
SRC_1VII="${1:-$ROOT/.stock-fw/1VII}"
SRC_A15="${2:-$ROOT/.stock-fw/extracted}"
DST="$HERE/proprietary"
LIST="$HERE/proprietary-files.txt"

if [[ ! -d "$SRC_1VII/vendor" ]]; then
    echo "ERROR: 1VII stock extract not found: $SRC_1VII" >&2
    exit 1
fi
if [[ ! -d "$SRC_A15/vendor" ]]; then
    echo "ERROR: A15 stock extract not found: $SRC_A15" >&2
    exit 1
fi

missing=0
mismatch=0
ok=0
while IFS= read -r line; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    origin="1vii"
    rel="$line"
    if [[ "$line" == *:* ]]; then
        origin="${line%%:*}"
        rel="${line#*:}"
    fi
    dest="$DST/$rel"
    if [[ "$origin" == "port" ]]; then
        if [[ ! -f "$dest" ]]; then
            echo "MISSING(port): $rel" >&2
            missing=$((missing + 1))
        else
            ok=$((ok + 1))
        fi
        continue
    fi
    case "$origin" in
        1vii) src="$SRC_1VII/$rel" ;;
        a15)  src="$SRC_A15/$rel" ;;
        *)    echo "ERROR: unknown origin '$origin' for $rel" >&2; exit 1 ;;
    esac
    if [[ ! -f "$src" ]]; then
        echo "MISSING($origin): $rel" >&2
        missing=$((missing + 1))
        continue
    fi
    if [[ "$CHECK_ONLY" -eq 1 ]]; then
        if [[ ! -f "$dest" ]]; then
            echo "MISSING(dest): $rel" >&2
            missing=$((missing + 1))
            continue
        fi
        m_src="$(md5sum "$src" | cut -d' ' -f1)"
        m_dst="$(md5sum "$dest" | cut -d' ' -f1)"
        if [[ "$m_src" != "$m_dst" ]]; then
            echo "MISMATCH($origin): $rel ($m_dst != $m_src)" >&2
            mismatch=$((mismatch + 1))
        else
            ok=$((ok + 1))
        fi
    else
        mkdir -p "$(dirname "$dest")"
        cp -a "$src" "$dest"
        echo "OK($origin) $rel"
        ok=$((ok + 1))
    fi
done < "$LIST"

if [[ "$missing" -gt 0 || "$mismatch" -gt 0 ]]; then
    echo "FAILED: missing=$missing mismatch=$mismatch" >&2
    exit 1
fi

echo "OK/$ok file, 0 mismatch"
