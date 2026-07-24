#!/usr/bin/env bash
set -u

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_ROOT/config/project.env" >/dev/null

status=0

check_file() {
    local label="$1"
    local path="$2"

    if [[ -s "$path" ]]; then
        echo "PASS  $label: $path"
    else
        echo "FAIL  $label missing/empty: $path"
        status=1
    fi
}

echo "========================================"
echo " AES-128 PHYSICAL DESIGN INPUT AUDIT"
echo "========================================"

check_file "gate netlist" \
    "$PROJECT_ROOT/synthesis/netlist/aes_top_netlist.v"

check_file "functional SDC" \
    "$PROJECT_ROOT/constraints/aes_top.sdc"

check_file "reset SDC" \
    "$PROJECT_ROOT/constraints/aes_top_reset.sdc"

check_file "slow Liberty" "$SLOW_LIB"
check_file "fast Liberty" "$FAST_LIB"
check_file "technology/cell LEF" "$TECH_LEF"
check_file "MMMC" "$PROJECT_ROOT/sta/mmmc/mmmc.tcl"

if command -v innovus >/dev/null 2>&1; then
    echo "PASS  Innovus executable: $(command -v innovus)"
else
    echo "FAIL  Innovus executable not found"
    status=1
fi

if grep -Eq \
    "^[[:space:]]*module[[:space:]]+${TOP_MODULE}([[:space:](]|$)" \
    "$PROJECT_ROOT/synthesis/netlist/aes_top_netlist.v"; then
    echo "PASS  top module found: $TOP_MODULE"
else
    echo "FAIL  top module not found: $TOP_MODULE"
    status=1
fi

physical_cells=$(
    awk '
        $1 == "MACRO" {
            name = toupper($2)
            if (name ~ /(TAP|WELL|ENDCAP|BOUNDARY)/) {
                print $2
            }
        }
    ' "$TECH_LEF" | sort -u
)

filler_cells=$(
    awk '
        $1 == "MACRO" && toupper($2) ~ /^FILL/ {
            print $2
        }
    ' "$TECH_LEF" | sort -u
)

if [[ -n "$physical_cells" ]]; then
    echo "INFO  tap/endcap candidates:"
    printf '%s\n' "$physical_cells"
else
    echo "WARN  no TAP/ENDCAP/WELL/BOUNDARY cells found"
fi

if [[ -n "$filler_cells" ]]; then
    echo "PASS  filler cells found:"
    printf '%s\n' "$filler_cells"
else
    echo "WARN  no filler cells found"
fi

if find "$GPDK045_DIR" -maxdepth 3 -type f \
    \( -iname '*qrc*' -o -iname '*captable*' \) |
    grep -q .; then
    echo "PASS  RC technology file candidate found"
else
    echo "WARN  no QRC/cap-table file; non-signoff extraction will be used"
fi

if find "$GPDK045_DIR" -maxdepth 3 -type f \
    \( -iname '*stream*map*' -o -iname '*layer*map*' \) |
    grep -q .; then
    echo "PASS  GDS stream map candidate found"
else
    echo "WARN  no GDS stream map found; GDS export requires a project map"
fi

echo "========================================"

if (( status == 0 )); then
    echo "PD INPUT AUDIT: PASS"
else
    echo "PD INPUT AUDIT: FAIL"
fi

exit "$status"
