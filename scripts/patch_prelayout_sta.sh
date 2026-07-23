#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="${PROJECT_ROOT:-$HOME/Desktop/AES128}"
TARGET_FILE="$PROJECT_ROOT/sta/scripts/prelayout_sta.tcl"

if [[ ! -f "$TARGET_FILE" ]]; then
    echo "ERROR: File không tồn tại:"
    echo "  $TARGET_FILE"
    exit 1
fi

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="${TARGET_FILE}.bak_${TIMESTAMP}"

cp -p "$TARGET_FILE" "$BACKUP_FILE"

echo "Backup:"
echo "  $BACKUP_FILE"

python3 - "$TARGET_FILE" <<'PY'
from pathlib import Path
import re
import sys

target = Path(sys.argv[1])
text = target.read_text(encoding="utf-8")

BEGIN_TAG = "# >>> AES128 AUTO ENV CHECK BEGIN >>>"
END_TAG = "# <<< AES128 AUTO ENV CHECK END <<<"

TAIL_BEGIN_TAG = "# >>> AES128 AUTO COMPLETION BLOCK BEGIN >>>"
TAIL_END_TAG = "# <<< AES128 AUTO COMPLETION BLOCK END <<<"

env_block = r'''# >>> AES128 AUTO ENV CHECK BEGIN >>>
# ============================================================
# Required environment-variable checks
# ============================================================

set required_env_vars {
    PROJECT_ROOT
    TOP_MODULE
    CLOCK_PORT
    RESET_PORT
    MAX_CPUS
    SLOW_LIB
    FAST_LIB
    TECH_LEF
    CELL_LEF
}

foreach var_name $required_env_vars {
    if {![info exists ::env($var_name)]} {
        error "Required environment variable is not defined: $var_name"
    }

    if {$::env($var_name) eq ""} {
        error "Required environment variable is empty: $var_name"
    }
}

if {![string is integer -strict $::env(MAX_CPUS)]} {
    error "MAX_CPUS must be an integer, got: $::env(MAX_CPUS)"
}

if {$::env(MAX_CPUS) < 1} {
    error "MAX_CPUS must be greater than zero"
}

setMultiCpuUsage -localCpu $::env(MAX_CPUS)

puts "============================================================"
puts "AES-128 pre-layout STA"
puts "============================================================"
puts "PROJECT_ROOT : $::env(PROJECT_ROOT)"
puts "TOP_MODULE   : $::env(TOP_MODULE)"
puts "CLOCK_PORT   : $::env(CLOCK_PORT)"
puts "RESET_PORT   : $::env(RESET_PORT)"
puts "MAX_CPUS     : $::env(MAX_CPUS)"
puts "SLOW_LIB     : $::env(SLOW_LIB)"
puts "FAST_LIB     : $::env(FAST_LIB)"
puts "TECH_LEF     : $::env(TECH_LEF)"
puts "CELL_LEF     : $::env(CELL_LEF)"
puts "============================================================"
# <<< AES128 AUTO ENV CHECK END <<<
'''

tail_block = r'''# >>> AES128 AUTO COMPLETION BLOCK BEGIN >>>
# ------------------------------------------------------------
# Save pre-layout STA checkpoint
# ------------------------------------------------------------
file mkdir [file join $::env(PROJECT_ROOT) sta checkpoints]

saveDesign \
    [file join \
        $::env(PROJECT_ROOT) \
        sta \
        checkpoints \
        prelayout_sta.enc]

# ------------------------------------------------------------
# Create completion marker for the shell wrapper
# ------------------------------------------------------------
file mkdir [file join $::env(PROJECT_ROOT) sta logs]

set done_file \
    [file join $::env(PROJECT_ROOT) sta logs prelayout_sta.done]

set fp [open $done_file "w"]
puts $fp "PRELAYOUT_STA_COMPLETE"
close $fp

puts "PRELAYOUT_STA_COMPLETE"
# <<< AES128 AUTO COMPLETION BLOCK END <<<

exit
'''

# ------------------------------------------------------------
# 1. Normalize line endings
# ------------------------------------------------------------
text = text.replace("\r\n", "\n").replace("\r", "\n")

# ------------------------------------------------------------
# 2. Remove previously generated environment-check block
# ------------------------------------------------------------
managed_env_pattern = re.compile(
    rf"(?ms)^[ \t]*{re.escape(BEGIN_TAG)}.*?"
    rf"^[ \t]*{re.escape(END_TAG)}[ \t]*\n*"
)

text = managed_env_pattern.sub("", text)

# ------------------------------------------------------------
# 3. Remove a legacy unmanaged required_env_vars block
#
# Only removes a block that begins with:
#   set required_env_vars {
#
# and ends at:
#   setMultiCpuUsage -localCpu $::env(MAX_CPUS)
# ------------------------------------------------------------
legacy_env_pattern = re.compile(
    r'''(?ms)
        ^[ \t]*\#\s*=+[^\n]*\n
        [ \t]*\#\s*Required\s+environment-variable\s+checks[^\n]*\n
        [ \t]*\#\s*=+[^\n]*\n
        .*?
        ^[ \t]*setMultiCpuUsage
        [ \t]+-localCpu
        [ \t]+\$::env\(MAX_CPUS\)
        [ \t]*\n*
    ''',
    re.VERBOSE,
)

text = legacy_env_pattern.sub("", text)

# Fallback for the same block without the heading comments.
legacy_env_no_heading = re.compile(
    r'''(?ms)
        ^[ \t]*set[ \t]+required_env_vars[ \t]*\{.*?
        ^[ \t]*setMultiCpuUsage
        [ \t]+-localCpu
        [ \t]+\$::env\(MAX_CPUS\)
        [ \t]*\n*
    ''',
    re.VERBOSE,
)

text = legacy_env_no_heading.sub("", text)

# ------------------------------------------------------------
# 4. Remove previously generated completion block
# ------------------------------------------------------------
managed_tail_pattern = re.compile(
    rf"(?ms)^[ \t]*{re.escape(TAIL_BEGIN_TAG)}.*?"
    rf"^[ \t]*{re.escape(TAIL_END_TAG)}[ \t]*\n*"
    rf"(?:^[ \t]*exit[ \t]*\n*)?"
)

text = managed_tail_pattern.sub("", text)

# ------------------------------------------------------------
# 5. Remove known legacy completion block at end of file
# ------------------------------------------------------------
legacy_tail_patterns = [
    # Block beginning at the "Save pre-layout STA checkpoint" heading.
    re.compile(
        r'''(?ms)
            ^[ \t]*\#\s*-+[ \t]*\n
            [ \t]*\#\s*Save\s+pre-layout\s+STA\s+checkpoint[^\n]*\n
            [ \t]*\#\s*-+[ \t]*\n
            .*?
            ^[ \t]*exit[ \t]*$
            [ \t]*\n*\Z
        ''',
        re.VERBOSE,
    ),

    # Block beginning directly at saveDesign.
    re.compile(
        r'''(?ms)
            ^[ \t]*saveDesign
            [ \t]+(?:sta/checkpoints/prelayout_sta\.enc|\[file[^\n]*)
            .*?
            ^[ \t]*exit[ \t]*$
            [ \t]*\n*\Z
        ''',
        re.VERBOSE,
    ),
]

for pattern in legacy_tail_patterns:
    updated = pattern.sub("", text)

    if updated != text:
        text = updated
        break

# ------------------------------------------------------------
# 6. Remove a final standalone exit, because the canonical
#    completion block will add it again.
# ------------------------------------------------------------
text = re.sub(
    r"(?ms)\n[ \t]*exit[ \t]*\n*[ \t]*\Z",
    "\n",
    text,
)

# ------------------------------------------------------------
# 7. Remove empty leading/trailing lines
# ------------------------------------------------------------
text = text.strip()

# ------------------------------------------------------------
# 8. Preserve a Tcl shebang if the file has one
# ------------------------------------------------------------
if text.startswith("#!"):
    first_line, separator, remainder = text.partition("\n")

    if separator:
        final_text = (
            first_line.rstrip()
            + "\n\n"
            + env_block.strip()
            + "\n\n"
            + remainder.strip()
            + "\n\n"
            + tail_block.strip()
            + "\n"
        )
    else:
        final_text = (
            first_line.rstrip()
            + "\n\n"
            + env_block.strip()
            + "\n\n"
            + tail_block.strip()
            + "\n"
        )
else:
    final_text = (
        env_block.strip()
        + "\n\n"
        + text
        + "\n\n"
        + tail_block.strip()
        + "\n"
    )

target.write_text(final_text, encoding="utf-8")
PY

echo
echo "Đã sửa:"
echo "  $TARGET_FILE"

echo
echo "Kiểm tra block đầu file:"
echo "------------------------------------------------------------"
sed -n '1,85p' "$TARGET_FILE"

echo
echo "Kiểm tra block cuối file:"
echo "------------------------------------------------------------"
tail -60 "$TARGET_FILE"

echo
echo "Kiểm tra số lần xuất hiện của các block:"
ENV_BEGIN_COUNT="$(
    grep -c '^# >>> AES128 AUTO ENV CHECK BEGIN >>>$' \
        "$TARGET_FILE" || true
)"

ENV_END_COUNT="$(
    grep -c '^# <<< AES128 AUTO ENV CHECK END <<<$' \
        "$TARGET_FILE" || true
)"

TAIL_BEGIN_COUNT="$(
    grep -c '^# >>> AES128 AUTO COMPLETION BLOCK BEGIN >>>$' \
        "$TARGET_FILE" || true
)"

TAIL_END_COUNT="$(
    grep -c '^# <<< AES128 AUTO COMPLETION BLOCK END <<<$' \
        "$TARGET_FILE" || true
)"

EXIT_COUNT="$(
    grep -c '^[[:space:]]*exit[[:space:]]*$' \
        "$TARGET_FILE" || true
)"

printf '  Environment block begin : %s\n' "$ENV_BEGIN_COUNT"
printf '  Environment block end   : %s\n' "$ENV_END_COUNT"
printf '  Completion block begin  : %s\n' "$TAIL_BEGIN_COUNT"
printf '  Completion block end    : %s\n' "$TAIL_END_COUNT"
printf '  Standalone exit count   : %s\n' "$EXIT_COUNT"

if [[ "$ENV_BEGIN_COUNT" -ne 1 ]] ||
   [[ "$ENV_END_COUNT" -ne 1 ]] ||
   [[ "$TAIL_BEGIN_COUNT" -ne 1 ]] ||
   [[ "$TAIL_END_COUNT" -ne 1 ]] ||
   [[ "$EXIT_COUNT" -ne 1 ]]; then
    echo
    echo "ERROR: Kết quả patch không hợp lệ."
    echo "Khôi phục bằng:"
    echo "  cp '$BACKUP_FILE' '$TARGET_FILE'"
    exit 1
fi

echo
echo "PASS: prelayout_sta.tcl đã được patch thành công."
echo
echo "Có thể khôi phục file cũ bằng:"
echo "  cp '$BACKUP_FILE' '$TARGET_FILE'"
