# AES-128 reset removal fix

## What changed

- Added a two-stage `rst_sync_ff` synchronizer in `rtl/aes_top.v`.
- External `rst_n` asynchronously resets only the synchronizer stages.
- AES state registers and `controller` now use the synchronized
  `rst_core_n`/`rst_sync_n` indication as a synchronous reset.
- Updated `tb/tb_aes_top.v` to release external reset away from the active
  clock edge and wait for the synchronizer to settle.
- Functional STA sets external `rst_n` inactive with `set_case_analysis 1`.
  This separates normal-mode timing from the intentionally asynchronous
  synchronizer input.
- Added `scripts/check_reset_sync.sh` and
  `scripts/run_reset_fix_flow.sh`.

## Run the complete verification flow

```bash
cd ~/Desktop/AES128_reset_fixed
./scripts/run_reset_fix_flow.sh
```

The script runs:

1. Reset-structure checks.
2. RTL simulation.
3. GPDK045 synthesis.
4. Gate-level simulation.
5. Post-synthesis reset checks.
6. Pre-layout STA.
7. STA stage-gate and removal summary.

The reset fix is successful when the final summary contains:

```text
Async-control removal violations: 0
PASS  functional STA has no removal violations
```

Datapath hold and DRV are separate closure items and may still require
Placement/CTS optimization.
