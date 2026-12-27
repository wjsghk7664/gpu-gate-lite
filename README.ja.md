[English](README.md) | [한국어](README.ko.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

# gpu-gate-lite

クラウド Linux NVIDIA GPU を借りた直後、50GB 以上のモデル重みをダウンロードする前に **1 秒で電力制限・スロットリング・残留 VRAM・PCIe レーン低下を検出するインストール不要の診断スクリプト**（`nvidia-smi` と Python 3 標準ライブラリのみ）です。

## クイック実行（リモート側へのインストール不要）

```bash
ssh -p <PORT> root@<HOST> 'bash -s' < gpu_gate_lite.sh
```

ローカルの Linux NVIDIA ホストで直接実行する場合：

```bash
bash gpu_gate_lite.sh
```

## 実行出力例（3× V100 Linux ホストでの実測検出例）

```text
[GPU0] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=300/300W | Idle=23.4W 0% 0MiB 36C | PCIe cur=Gen3x16 max=Gen3x16
[GPU1] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=160/300W | Idle=26.0W 0% 0MiB 34C | PCIe cur=Gen3x16 max=Gen3x16
[GPU2] Tesla V100-PCIE-32GB | VRAM=32768MiB | TDP=250/250W | Idle=23.6W 0% 0MiB 29C | PCIe cur=Gen3x16 max=Gen3x16
GATE1_FAIL: GPU1 power.limit 160.0W < default_limit 300.0W (TDP capped)
```

終了コード `10` を即座に返し、モデルダウンロードやベンチマーク開始前にサイレント電力制限のかかった GPU を検知します。

## チェック項目

- **TDP 制限（電力キャップ）**：`power.limit < power.default_limit` を検出すると即座に不合格（終了コード `10`）。
- **アイドル異常・ゾンビプロセス**：アイドル消費電力 `>= 100W`、GPU 使用率 `> 5%`、残留 VRAM `> 1024 MiB` の場合に不合格。
- **ハードウェアスロットル 4 項目**：`sw_power_cap`、`hw_slowdown`、`hw_thermal_slowdown`、`hw_power_brake_slowdown` のアクティブ状態を検査（現行 `clocks_event_reasons`・旧 `clocks_throttle_reasons` 両対応）。
- **PCIe ライザー/スロット劣化**：アクティブレーン幅が最大レーン幅を下回る場合に不合格。

## フル版・オールインワンバンドル（`GPU-Gate Pro` `$5` / `Complete Bundle` `$7`）

`gpu-gate-lite` は MIT ライセンスの無料ツールです。クラウド GPU を頻繁に利用したり、ローカル Linux AI サーバーを運用したりする方で、実測帯域プローブ・フリート自動化・運用デプロイキットまで一式必要な場合はフル版（買い切り・永久ライセンス）をご利用ください：

- **[Complete Local-AI Server Bundle — 個人ライセンス (`$7`・一番お得)](https://buy.polar.sh/polar_cl_heMQBNNvYCehHSRxexo3MEbbeOpRAwTxbMycj3KZCVO)** — **`GPU-Gate Pro`** + **`Local-LLM Ops Kit`**（VRAM/KV/Roofline CLI、`systemd` セキュリティテンプレート、ヘルスチェック、オフライン配備スクリプト）をすべて収録
- **[Complete Local-AI Server Bundle — チームライセンス・最大 5 席 (`$19`)](https://buy.polar.sh/polar_cl_sXGodDgUJpWKKcZSiFctiWlERz7uBev91mabE3hshlr)**
- **[GPU-Gate Pro 単体 — 個人 (`$5`)](https://buy.polar.sh/polar_cl_PHRjTEZ7kzDGUW3drDxPa5TruY4CT1u0aFP4V2S1VhT)** · **[チーム 5 席 (`$19`)](https://buy.polar.sh/polar_cl_Lv1dVMizH9oeJRaeJNu7qhXqxthQy79JpU07u0WumlP)**
- **[Local-LLM Ops Kit 単体 — 個人 (`$5`)](https://buy.polar.sh/polar_cl_n5QW1tYVVbAvRNQeS3FZCcVgZ17Jsy57aOvRp0rrV0o)** · **[チーム 5 席 (`$15`)](https://buy.polar.sh/polar_cl_zpn1WOr3en7ip9ssKVysf4kMOkWHjIM02GYNP0JwzA4)**
- **無料コンパニオンツール & 技術記事**：**[Web GPU Roofline & VRAM 計算機](https://wjsghk7664.github.io/gpu-roofline-calc/)** · **[Medium 英語記事：The Hidden Cloud GPU Tax](https://medium.com/@karwin7664/the-hidden-cloud-gpu-tax-power-caps-deverified-hosts-and-why-i-never-rent-without-a-5-second-b85826b78391)**

| 機能 | `gpu-gate-lite`（無料・MIT） | `GPU-Gate Pro`（`$5`） |
|---|---|---|
| Gate 1（`nvidia-smi` TDP・アイドル・4種スロットル・PCIe幅） | 含む | 含む |
| 22 種の NVIDIA GPU SKU 基準値（8GB 4060 Ti/5060 Ti 混入、RTX 5090 575W、H100 700W 検証） | — | 含む |
| Gate 2：512 MiB pinned H2D/D2H + HBM/GDDR D2D 実測プローブ（**`nvcc` 不要**で `libcuda.so.1` Driver API 動作） | — | 含む |
| 負荷後のクロック・スロットルおよび XID-79 生存確認 | — | 含む |
| Gate 3：コンテナ cgroup v1/v2 実効 RAM および `/workspace` 空きディスク容量検査 | — | 含む |
| 返金・サポート申請用 JSON / Markdown 診断レポート出力（`--json-out`, `--md-out`） | — | 含む |
| `gpu_fleet.py`：依存なし Vast.ai スキャナー（時間+ディスク+DL実総額順位、`deverified` 除外、永続ブラックリスト、`--confirm` 安全機構、返金チケット生成） | — | 含む |

## ライセンス

MIT License — [`LICENSE`](LICENSE) を参照してください。
