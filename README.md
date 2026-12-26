[English](README.md) | [한국어](README.ko.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

# gpu-gate-lite

A 1-second, zero-install Linux sanity check (`nvidia-smi` + Python 3 stdlib) to catch power-capped, thermally throttled, noisy-neighbor, or PCIe-degraded cloud GPUs over SSH before you download 50+ GB of model weights.

## Quick Run (Zero Remote Install)

```bash
ssh -p <PORT> root@<HOST> 'bash -s' < gpu_gate_lite.sh
```

Or locally on any Linux NVIDIA host:

```bash
bash gpu_gate_lite.sh
```

## Example Output (Real Catch on a 3× V100 Linux Host)

```text
[GPU0] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=300/300W | Idle=23.4W 0% 0MiB 36C | PCIe cur=Gen3x16 max=Gen3x16
[GPU1] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=160/300W | Idle=26.0W 0% 0MiB 34C | PCIe cur=Gen3x16 max=Gen3x16
[GPU2] Tesla V100-PCIE-32GB | VRAM=32768MiB | TDP=250/250W | Idle=23.6W 0% 0MiB 29C | PCIe cur=Gen3x16 max=Gen3x16
GATE1_FAIL: GPU1 power.limit 160.0W < default_limit 300.0W (TDP capped)
```

Exit code `10` immediately flags the silently power-capped GPU before you start downloading weights or running benchmarks.

## What It Checks

- **TDP caps**: Fails if `power.limit < power.default_limit` (exit code `10`).
- **Noisy neighbors / zombie jobs**: Fails if idle power >= `100W`, GPU utilization > `5%`, or residual VRAM > `1024 MiB`.
- **Active hardware throttles**: Fails on active `sw_power_cap`, `hw_slowdown`, `hw_thermal_slowdown`, or `hw_power_brake_slowdown` (supports both modern `clocks_event_reasons` and legacy `clocks_throttle_reasons`).
- **Degraded PCIe risers**: Fails if active lane width drops below reported max lane width.

## Full Version: `GPU-Gate Pro` (`$5` Individual / `$19` Team)

`gpu-gate-lite` is free and MIT-licensed. If you rent cloud GPUs frequently and want the full zero-dependency toolkit (one-time purchase, perpetual license):

- **[Get GPU-Gate Pro — Individual License (`$5`)](https://buy.polar.sh/polar_cl_PHRjTEZ7kzDGUW3drDxPa5TruY4CT1u0aFP4V2S1VhT)**
- **[Get GPU-Gate Pro — Team License, up to 5 seats (`$19`)](https://buy.polar.sh/polar_cl_Lv1dVMizH9oeJRaeJNu7qhXqxthQy79JpU07u0WumlP)**

| Capability | `gpu-gate-lite` (Free, MIT) | `GPU-Gate Pro` (`$5`) |
|---|---|---|
| Gate 1 (`nvidia-smi` TDP, idle, 4 throttles, PCIe width) | Included | Included |
| 22 NVIDIA GPU SKU floors (catches 8 GB 4060 Ti / 5060 Ti, RTX 5090 575W, H100 700W) | — | Included |
| Gate 2: 512 MiB pinned H2D/D2H + HBM/GDDR D2D probe (works even **without `nvcc`** via `libcuda.so.1` Driver API) | — | Included |
| Post-load clock/throttle & XID-79 survival check | — | Included |
| Gate 3: Container cgroup v1/v2 effective RAM & `/workspace` disk floor | — | Included |
| JSON & Markdown support/refund evidence reports (`--json-out`, `--md-out`) | — | Included |
| `gpu_fleet.py`: Zero-dep Vast.ai scanner (true `hours + disk + download` cost ranking, blocks `deverified` hosts, persistent blacklist, `--confirm` interlock, refund ticket builder) | — | Included |

## License

MIT License — see `LICENSE`.
