# 8-Channel Automatic Gain Control (`8C_AGC`) — Verilog RTL

[![RTL Simulation CI](https://github.com/INIYA-1010/8C_AGC/actions/workflows/rtl-sim.yml/badge.svg)](https://github.com/INIYA-1010/8C_AGC/actions/workflows/rtl-sim.yml)
![Language](https://img.shields.io/badge/HDL-Verilog--2005-blue)
![Channels](https://img.shields.io/badge/Channels-8%20Parallel%20ADC%20Paths-informational)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

An **8-Channel Digital Automatic Gain Control (`top_agc_8ch`)** core implemented in synthesizable Verilog HDL. Each of the 8 `24-bit` ADC channels supports independent **AGC (Automatic Gain Control)** and **MGC (Manual Gain Control)** modes with RMS/temporal averaging, reference comparison, error detection, and 8-bit gain lookup generation.

---

## Architecture

```mermaid
flowchart LR
    ADC["8 x 24-bit ADC Inputs
adc_data_ch1..ch8"] --> AVG["temp_avg
Temporal / VRMS Averaging"]
    AVG --> CMP["comp
Compare vs ref_value_ch1..8"]
    CMP --> ERR["error_detection
Error & Decision Logic"]
    MGC["mgc_en / mgc_ctrl_word_ch1..8"] --> LUT["lut
Gain Mapping & Mux"]
    ERR --> LUT
    LUT --> OUT["8 x 8-bit Gain Outputs
agc_value_ch1..ch8"]
```

## Key Modules
| File | Module | Role |
|---|---|---|
| [`design/top_agc_8ch.v`](design/top_agc_8ch.v) | `top_agc_8ch` | Top-level 8-channel AGC controller (`CH1`–`CH8`) |
| [`design/top_agc.v`](design/top_agc.v) | `top_agc` | Single-channel AGC datapath |
| [`design/tem_avg.v`](design/tem_avg.v) | `temp_avg` | `24-bit` temporal signal averager |
| [`design/comp.v`](design/comp.v) | `comp` | `24-bit` VRMS vs reference comparator |
| [`design/error_detection.v`](design/error_detection.v) | `error_detection` | Gain error step calculator |
| [`design/lut.v`](design/lut.v) | `lut` | Lookup table & AGC/MGC gain selector (`8-bit` output) |

---

## Quick Simulation (Icarus Verilog)
```bash
git clone https://github.com/INIYA-1010/8C_AGC.git
cd 8C_AGC
iverilog -g2005 -o sim.vvp design/comp.v design/error_detection.v design/lut.v design/tem_avg.v design/top_agc_8ch.v tb/tb_top_agc_8ch.v
vvp sim.vvp
```
