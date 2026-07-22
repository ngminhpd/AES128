#!/usr/bin/env bash

# Script này phải được source để các biến license tồn tại
# trong shell hoặc script gọi nó.

LICENSE_FILE="$HOME/Downloads/cadence.dat"
LICENSE_DIR="$HOME/Downloads/ocad/tools/licsrv/bin/bin.cds"
LICENSE_BIN="$LICENSE_DIR/lmgrd"
LMUTIL_BIN="$LICENSE_DIR/lmutil"
LICENSE_LOG="/tmp/cadence_lmgrd.log"
LICENSE_SERVER="20030@localhost"

cadence_license_fail()
{
    echo "ERROR: $*" >&2

    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
        return 1
    else
        exit 1
    fi
}

if [[ ! -f "$LICENSE_FILE" ]]; then
    cadence_license_fail "Không tìm thấy license: $LICENSE_FILE"
fi

if [[ ! -x "$LICENSE_BIN" ]]; then
    cadence_license_fail "Không tìm thấy lmgrd: $LICENSE_BIN"
fi

export CDS_LIC_FILE="$LICENSE_SERVER"
export LM_LICENSE_FILE="$LICENSE_SERVER"

license_is_ready()
{
    # Kiểm tra bằng lmutil nếu có.
    if [[ -x "$LMUTIL_BIN" ]]; then
        "$LMUTIL_BIN" lmstat \
            -c "$LICENSE_SERVER" \
            -a >/dev/null 2>&1
        return $?
    fi

    # Phương án dự phòng.
    pgrep -x lmgrd >/dev/null 2>&1 &&
    pgrep -x cdslmd >/dev/null 2>&1
}

if ! license_is_ready; then
    echo "Starting Cadence license server..."

    "$LICENSE_BIN" \
        -c "$LICENSE_FILE" \
        -l "$LICENSE_LOG"

    # Chờ license daemon khởi động, tối đa khoảng 10 giây.
    for _ in {1..10}; do
        sleep 1

        if license_is_ready; then
            break
        fi
    done
fi

if ! license_is_ready; then
    echo "ERROR: Cadence license server không khởi động được." >&2
    echo "License log: $LICENSE_LOG" >&2

    if [[ -f "$LICENSE_LOG" ]]; then
        tail -40 "$LICENSE_LOG" >&2
    fi

    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
        return 1
    else
        exit 1
    fi
fi

echo "Cadence license ready: $CDS_LIC_FILE"
