#!/usr/bin/env bash

export PDK_ROOT="/home/quan/.volare/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af"
export PDK="sky130A"
export STD_CELL_LIBRARY="sky130_fd_sc_hd"

export LIBERTY_FILE="$PDK_ROOT/$PDK/libs.ref/$STD_CELL_LIBRARY/lib/${STD_CELL_LIBRARY}__tt_025C_1v80.lib"

echo "PDK_ROOT=$PDK_ROOT"
echo "PDK=$PDK"
echo "STD_CELL_LIBRARY=$STD_CELL_LIBRARY"
echo "LIBERTY_FILE=$LIBERTY_FILE"

if [[ ! -d "$PDK_ROOT/$PDK" ]]; then
    echo "ERROR: Không tìm thấy PDK tại:"
    echo "$PDK_ROOT/$PDK"
    return 1 2>/dev/null || exit 1
fi

if [[ ! -f "$LIBERTY_FILE" ]]; then
    echo "ERROR: Không tìm thấy Liberty tại:"
    echo "$LIBERTY_FILE"
    return 1 2>/dev/null || exit 1
fi

echo "PASS: Sky130 environment ready"
