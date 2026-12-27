[English](README.md) | [한국어](README.ko.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

# gpu-gate-lite

一款零安装、1 秒完成检测的 Linux 云端 NVIDIA GPU 体检脚本（仅依赖 `nvidia-smi` 与 Python 3 标准库），在下载 50+ GB 模型权重之前即可通过 SSH 识别限电、降频、残留显存或 PCIe 降速节点。

## 快速运行（远程主机无需安装）

```bash
ssh -p <PORT> root@<HOST> 'bash -s' < gpu_gate_lite.sh
```

或在本地 Linux NVIDIA 主机上直接运行：

```bash
bash gpu_gate_lite.sh
```

## 实测输出示例（3× V100 Linux 主机真实检出案例）

```text
[GPU0] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=300/300W | Idle=23.4W 0% 0MiB 36C | PCIe cur=Gen3x16 max=Gen3x16
[GPU1] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=160/300W | Idle=26.0W 0% 0MiB 34C | PCIe cur=Gen3x16 max=Gen3x16
[GPU2] Tesla V100-PCIE-32GB | VRAM=32768MiB | TDP=250/250W | Idle=23.6W 0% 0MiB 29C | PCIe cur=Gen3x16 max=Gen3x16
GATE1_FAIL: GPU1 power.limit 160.0W < default_limit 300.0W (TDP capped)
```

脚本会立即返回退出码 `10`，在开始下载权重或跑分之前拦截被悄悄限制功耗的 GPU。

## 检测项目

- **功耗墙（TDP 限电）**：若 `power.limit < power.default_limit` 则立即判定失败（退出码 `10`）。
- **空载异常 / 残留进程**：空闲功耗 `>= 100W`、GPU 利用率 `> 5%` 或残留显存 `> 1024 MiB` 时判定失败。
- **4 项硬件降频标志**：检查 `sw_power_cap`、`hw_slowdown`、`hw_thermal_slowdown`、`hw_power_brake_slowdown`（同时兼容新版 `clocks_event_reasons` 与旧版 `clocks_throttle_reasons`）。
- **PCIe 通道降级**：当前活动通道宽度低于最大通道宽度时判定失败。

## 完整版与全套组合包（`GPU-Gate Pro` `$5` / `Complete Bundle` `$7`）

`gpu-gate-lite` 采用 MIT 协议完全免费。如果你频繁租用云端 GPU 或运维本地 Linux AI 服务器，需要实测带宽探针、车队自动化与部署运维套件，可获取完整版（一次性买断，永久授权）：

- **[获取 Complete Local-AI Server Bundle — 个人授权 (`$7`, 最超值)](https://buy.polar.sh/polar_cl_heMQBNNvYCehHSRxexo3MEbbeOpRAwTxbMycj3KZCVO)** — 完整包含 **`GPU-Gate Pro`** + **`Local-LLM Ops Kit`**（VRAM/KV/Roofline CLI、`systemd` 加固模板、健康检查与离线部署脚本）
- **[获取 Complete Local-AI Server Bundle — 团队授权，最多 5 席 (`$19`)](https://buy.polar.sh/polar_cl_sXGodDgUJpWKKcZSiFctiWlERz7uBev91mabE3hshlr)**
- **[单独获取 GPU-Gate Pro — 个人 (`$5`)](https://buy.polar.sh/polar_cl_PHRjTEZ7kzDGUW3drDxPa5TruY4CT1u0aFP4V2S1VhT)** · **[团队 5 席 (`$19`)](https://buy.polar.sh/polar_cl_Lv1dVMizH9oeJRaeJNu7qhXqxthQy79JpU07u0WumlP)**
- **[单独获取 Local-LLM Ops Kit — 个人 (`$5`)](https://buy.polar.sh/polar_cl_n5QW1tYVVbAvRNQeS3FZCcVgZ17Jsy57aOvRp0rrV0o)** · **[团队 5 席 (`$15`)](https://buy.polar.sh/polar_cl_zpn1WOr3en7ip9ssKVysf4kMOkWHjIM02GYNP0JwzA4)**
- **免费配套工具与深度文章**：**[在线 GPU Roofline 与显存计算器](https://wjsghk7664.github.io/gpu-roofline-calc/)** · **[Medium 英文技术文章：The Hidden Cloud GPU Tax](https://medium.com/@karwin7664/the-hidden-cloud-gpu-tax-power-caps-deverified-hosts-and-why-i-never-rent-without-a-5-second-b85826b78391)**

| 功能 | `gpu-gate-lite`（免费，MIT） | `GPU-Gate Pro`（`$5`） |
|---|---|---|
| Gate 1（`nvidia-smi` TDP、空载、4 项降频、PCIe 通道宽度） | 包含 | 包含 |
| 22 款 NVIDIA GPU 规格基线（拦截 8GB 4060 Ti/5060 Ti、RTX 5090 575W、H100 700W） | — | 包含 |
| Gate 2：512 MiB 锁页 H2D/D2H + HBM/GDDR D2D 带宽实测（**无需 `nvcc`**，通过 `libcuda.so.1` Driver API 运行） | — | 包含 |
| 负载后频率/降频与 XID-79 存活复检 | — | 包含 |
| Gate 3：容器 cgroup v1/v2 实际可用内存与 `/workspace` 磁盘空间检查 | — | 包含 |
| JSON 与 Markdown 退款/工单举证报告（`--json-out`、`--md-out`） | — | 包含 |
| `gpu_fleet.py`：零依赖 Vast.ai 扫描器（按时长+磁盘+下载真实总价排序、过滤 `deverified` 主机、持久化黑名单、`--confirm` 安全锁、退款工单生成） | — | 包含 |

## 许可证

MIT License — 详见 [`LICENSE`](LICENSE)。
