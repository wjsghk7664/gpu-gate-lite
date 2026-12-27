[English](README.md) | [한국어](README.ko.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

# gpu-gate-lite

클라우드 Linux NVIDIA GPU를 빌린 직후, 50GB+ 모델 가중치를 내려받기 전에 **1초 만에 전력 제한·스로틀링·잔류 VRAM·PCIe 레인 저하를 잡아내는 무설치 진단 스크립트**(`nvidia-smi` + Python 3 표준 라이브러리 전용)입니다.

## 빠른 실행 (원격 서버 설치 불필요)

```bash
ssh -p <PORT> root@<HOST> 'bash -s' < gpu_gate_lite.sh
```

로컬 Linux NVIDIA 서버에서 직접 실행:

```bash
bash gpu_gate_lite.sh
```

## 실제 실행 출력 예시 (3× V100 Linux 서버 실측 적발 사례)

```text
[GPU0] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=300/300W | Idle=23.4W 0% 0MiB 36C | PCIe cur=Gen3x16 max=Gen3x16
[GPU1] Tesla V100-SXM2-16GB | VRAM=16384MiB | TDP=160/300W | Idle=26.0W 0% 0MiB 34C | PCIe cur=Gen3x16 max=Gen3x16
[GPU2] Tesla V100-PCIE-32GB | VRAM=32768MiB | TDP=250/250W | Idle=23.6W 0% 0MiB 29C | PCIe cur=Gen3x16 max=Gen3x16
GATE1_FAIL: GPU1 power.limit 160.0W < default_limit 300.0W (TDP capped)
```

종료 코드 `10`을 즉시 반환해 모델 다운로드나 벤치마크를 시작하기 전에 몰래 전력 제한이 걸린 GPU를 차단합니다.

## 점검 항목

- **전력 제한(TDP 캡)**: `power.limit < power.default_limit` 감지 시 즉시 실패(종료 코드 `10`).
- **유휴 상태 이상 / 좀비 프로세스**: 유휴 소비전력 `>= 100W`, GPU 사용률 `> 5%`, 잔류 VRAM `> 1024 MiB` 시 실패.
- **하드웨어 스로틀 플래그 4종**: `sw_power_cap`, `hw_slowdown`, `hw_thermal_slowdown`, `hw_power_brake_slowdown` 활성화 여부 점검(최신 `clocks_event_reasons` 및 구형 `clocks_throttle_reasons` 모두 지원).
- **PCIe 라이저/슬롯 저하**: 현재 활성 레인 폭이 최대 레인 폭보다 낮으면 실패.

## 풀버전 & 올인원 번들 (`GPU-Gate Pro` `$5` / `Complete Bundle` `$7`)

`gpu-gate-lite`는 MIT 라이선스 무료 도구입니다. 클라우드 GPU를 자주 대여하거나 로컬 Linux AI 서버를 운영하며 실측 대역폭 프로브·플릿 자동화·배포 운영 키트까지 한 번에 필요하시다면 풀버전(1회 결제, 영구 라이선스)을 이용할 수 있습니다:

- **[Complete Local-AI Server Bundle — 개인 (`$7`, 추천)](https://buy.polar.sh/polar_cl_heMQBNNvYCehHSRxexo3MEbbeOpRAwTxbMycj3KZCVO)** — **`GPU-Gate Pro`** + **`Local-LLM Ops Kit`** (VRAM/KV/Roofline CLI, `systemd` 보안 템플릿, 헬스체크, 폐쇄망 오프라인 배포 스크립트) 전체 포함
- **[Complete Local-AI Server Bundle — 팀, 최대 5석 (`$19`)](https://buy.polar.sh/polar_cl_sXGodDgUJpWKKcZSiFctiWlERz7uBev91mabE3hshlr)**
- **[GPU-Gate Pro 단품 — 개인 (`$5`)](https://buy.polar.sh/polar_cl_PHRjTEZ7kzDGUW3drDxPa5TruY4CT1u0aFP4V2S1VhT)** · **[팀, 5석 (`$19`)](https://buy.polar.sh/polar_cl_Lv1dVMizH9oeJRaeJNu7qhXqxthQy79JpU07u0WumlP)**
- **[Local-LLM Ops Kit 단품 — 개인 (`$5`)](https://buy.polar.sh/polar_cl_n5QW1tYVVbAvRNQeS3FZCcVgZ17Jsy57aOvRp0rrV0o)** · **[팀, 5석 (`$15`)](https://buy.polar.sh/polar_cl_zpn1WOr3en7ip9ssKVysf4kMOkWHjIM02GYNP0JwzA4)**
- **무료 웹 도구 & 기술 에세이**: **[웹 GPU Roofline·VRAM 계산기](https://wjsghk7664.github.io/gpu-roofline-calc/)** · **[Medium 영문 에세이: The Hidden Cloud GPU Tax](https://medium.com/@karwin7664/the-hidden-cloud-gpu-tax-power-caps-deverified-hosts-and-why-i-never-rent-without-a-5-second-b85826b78391)**

| 기능 | `gpu-gate-lite` (무료, MIT) | `GPU-Gate Pro` (`$5`) |
|---|---|---|
| Gate 1 (`nvidia-smi` TDP, 유휴 상태, 스로틀 4종, PCIe 폭) | 포함 | 포함 |
| 22종 NVIDIA GPU SKU 기준치 (8GB 4060 Ti/5060 Ti 위장, RTX 5090 575W, H100 700W 검증) | — | 포함 |
| Gate 2: 512 MiB pinned H2D/D2H + HBM/GDDR D2D 실측 프로브 (**`nvcc` 없이도** `libcuda.so.1` Driver API로 동작) | — | 포함 |
| 부하 직후 클럭·스로틀 및 XID-79 생존 검증 | — | 포함 |
| Gate 3: 컨테이너 cgroup v1/v2 실사용 RAM 및 `/workspace` 디스크 여유 검증 | — | 포함 |
| 환불·지원 티켓용 JSON & Markdown 진단 리포트 출력 (`--json-out`, `--md-out`) | — | 포함 |
| `gpu_fleet.py`: 무의존 Vast.ai 스캐너(시간+디스크+다운로드 실비용 순위, `deverified` 호스트 차단, 영구 블랙리스트, `--confirm` 안전장치, 환불 티켓 생성) | — | 포함 |

## 라이선스

MIT License — [`LICENSE`](LICENSE) 참고.
