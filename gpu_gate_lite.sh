#!/usr/bin/env bash
# GPU-Gate Lite (MIT License) — 1-Second NVIDIA Cloud GPU Sanity Check
#
# Checks newly rented Linux NVIDIA hosts via nvidia-smi BEFORE you download models:
#   - power.limit vs power.default_limit (catches silent TDP caps)
#   - idle power draw (< 100W), GPU util (<= 5%), residual VRAM (<= 1024 MiB)
#   - all 4 clock throttle flags (sw_power_cap, hw_slowdown, hw_thermal, hw_power_brake)
#   - PCIe active vs max link gen/lanes (tolerates cloud VM [N/A] metadata)
#
# Usage:
#   bash gpu_gate_lite.sh
#   ssh -p <PORT> root@<HOST> 'bash -s' < gpu_gate_lite.sh
#
# Exit codes: 0 = PASS, 10 = FAIL

set -euo pipefail
export CUDA_DEVICE_ORDER=PCI_BUS_ID

command -v nvidia-smi >/dev/null 2>&1 || { echo "GATE1_FAIL: nvidia-smi not found"; exit 10; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 not found" >&2; exit 2; }

Q_EVENT="index,name,power.limit,power.default_limit,power.draw,utilization.gpu,memory.used,memory.total,temperature.gpu,clocks_event_reasons.sw_power_cap,clocks_event_reasons.hw_slowdown,clocks_event_reasons.hw_thermal_slowdown,clocks_event_reasons.hw_power_brake_slowdown,pcie.link.gen.current,pcie.link.width.current,pcie.link.gen.max,pcie.link.width.max"
Q_LEGACY="index,name,power.limit,power.default_limit,power.draw,utilization.gpu,memory.used,memory.total,temperature.gpu,clocks_throttle_reasons.sw_power_cap,clocks_throttle_reasons.hw_slowdown,clocks_throttle_reasons.hw_thermal_slowdown,clocks_throttle_reasons.hw_power_brake_slowdown,pcie.link.gen.current,pcie.link.width.current,pcie.link.gen.max,pcie.link.width.max"

if ! SMI_OUT=$(nvidia-smi --query-gpu="$Q_EVENT" --format=csv,noheader,nounits 2>/dev/null); then
  if ! SMI_OUT=$(nvidia-smi --query-gpu="$Q_LEGACY" --format=csv,noheader,nounits 2>&1); then
    echo "GATE1_FAIL: nvidia-smi query failed (possible XID 79 / broken driver): $SMI_OUT"
    exit 10
  fi
fi

python3 - "$SMI_OUT" <<'PY'
import sys

lines = [ln.strip() for ln in sys.argv[1].splitlines() if ln.strip()]
if not lines:
    print("GATE1_FAIL: No GPUs returned by nvidia-smi")
    sys.exit(10)

def fval(s):
    try:
        return float(s)
    except Exception:
        return -1.0

all_errs = []
for ln in lines:
    p = [x.strip() for x in ln.split(",")]
    if len(p) < 17:
        all_errs.append(f"malformed nvidia-smi line: {ln}")
        continue
    (idx, name, plim, pdef, pdraw, util, mem_u, mem_t, temp,
     sw_cap, hw_s, hw_t, hw_b, pgen_c, pwid_c, pgen_m, pwid_m) = p[:17]

    plim_f, pdef_f, pdraw_f = fval(plim), fval(pdef), fval(pdraw)
    util_f, mem_u_f, mem_t_f = fval(util), fval(mem_u), fval(mem_t)
    errs = []

    if plim_f <= 0:
        errs.append(f"GPU{idx} unreadable power.limit='{plim}'")
    elif pdef_f > 0 and plim_f < pdef_f - 1.0:
        errs.append(f"GPU{idx} power.limit {plim_f:.1f}W < default_limit {pdef_f:.1f}W (TDP capped)")
    if pdraw_f < 0 or pdraw_f >= 100.0:
        errs.append(f"GPU{idx} idle power.draw={pdraw_f:.1f}W (>=100W)")
    if util_f < 0 or util_f > 5.0:
        errs.append(f"GPU{idx} idle util={util_f:.1f}% (>5%)")
    if mem_u_f < 0 or mem_u_f > 1024.0:
        errs.append(f"GPU{idx} idle VRAM used={mem_u_f:.0f}MiB (>1024MiB)")

    for lbl, val in [("sw_power_cap", sw_cap), ("hw_slowdown", hw_s), ("hw_thermal", hw_t), ("hw_power_brake", hw_b)]:
        low = val.lower()
        if low == "active" or (low not in ("not active", "n/a", "[n/a]", "[not supported]") and "active" in low and "not" not in low):
            errs.append(f"GPU{idx} throttle {lbl}={val}")

    pwid_ci, pwid_mi = int(fval(pwid_c)), int(fval(pwid_m))
    if pwid_ci > 0 and pwid_mi > 0 and pwid_ci < pwid_mi:
        errs.append(f"GPU{idx} PCIe active width x{pwid_ci} < max x{pwid_mi} (degraded riser/slot)")

    print(
        f"[GPU{idx}] {name} | VRAM={mem_t_f:.0f}MiB | TDP={plim_f:.0f}/{pdef_f:.0f}W "
        f"| Idle={pdraw_f:.1f}W {util_f:.0f}% {mem_u_f:.0f}MiB {temp}C "
        f"| PCIe cur=Gen{pgen_c}x{pwid_c} max=Gen{pgen_m}x{pwid_m}"
    )
    all_errs.extend(errs)

if all_errs:
    print("GATE1_FAIL: " + "; ".join(all_errs))
    sys.exit(10)
print("GATE1_PASS")
PY
