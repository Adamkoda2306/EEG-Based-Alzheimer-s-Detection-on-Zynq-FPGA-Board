<div align="center">

<br/>

```
███████╗███████╗ ██████╗      ██████╗ ██████╗ ██╗ ██╗
██╔════╝██╔════╝██╔════╝     ██╔════╝ ██╔══██╗██║ ██║
█████╗  █████╗  ██║  ███╗    ██║  ███╗██████╔╝██║ ██║
██╔══╝  ██╔══╝  ██║   ██║    ██║   ██║██╔═══╝ ██║ ██║
███████╗███████╗╚██████╔╝    ╚██████╔╝██║     ███████╗
╚══════╝╚══════╝ ╚═════╝      ╚═════╝ ╚═╝     ╚══════╝
```

<h1>EEG-Based Alzheimer's Disease Detection</h1>
<h3>on Xilinx Zynq FPGA Board</h3>

<br/>

[![Platform](https://img.shields.io/badge/Platform-Xilinx%20Zynq%20FPGA-red?style=for-the-badge&logo=xilinx)](https://www.xilinx.com/)
[![Language](https://img.shields.io/badge/HDL-Verilog-blue?style=for-the-badge)](https://en.wikipedia.org/wiki/Verilog)
[![Python](https://img.shields.io/badge/Python-3.x-yellow?style=for-the-badge&logo=python)](https://python.org)
[![Tool](https://img.shields.io/badge/Tool-Vivado-orange?style=for-the-badge)](https://www.xilinx.com/products/design-tools/vivado.html)
[![ML](https://img.shields.io/badge/ML-Random%20Forest-green?style=for-the-badge&logo=scikit-learn)](https://scikit-learn.org/)
[![License](https://img.shields.io/badge/License-MIT-lightgrey?style=for-the-badge)](LICENSE)

<br/>

> **A complete end-to-end Machine Learning to FPGA deployment pipeline —**  
> from raw EEG signals to real-time Alzheimer's classification on hardware,  
> with zero processor involvement during inference.

<br/>

---

</div>

## 📌 Table of Contents

- [Overview](#-overview)
- [System Architecture](#-system-architecture)
- [Pipeline Workflow](#-pipeline-workflow)
- [EEG Feature Extraction](#-eeg-feature-extraction)
- [Machine Learning Model](#-machine-learning-model)
- [FPGA Hardware Design](#-fpga-hardware-design)
- [Output Peripherals](#-output-peripherals)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Results & Validation](#-results--validation)
- [Technical Stack](#-technical-stack)
- [Interview Insight](#-interview-insight)

---

## 🧠 Overview

Alzheimer's Disease (AD) is one of the most prevalent neurodegenerative disorders, and early detection is critical for effective intervention. This project presents a **fully hardware-accelerated Alzheimer's detection system** leveraging EEG (Electroencephalography) brain signals.

What makes this project unique is its **complete ML-to-FPGA workflow**:

| Stage | Description |
|---|---|
| 🧬 **Signal Processing** | Raw EEG recordings processed using MNE & SciPy in Python |
| 🤖 **Model Training** | Random Forest classifier trained on extracted brain features |
| 🔢 **Fixed-Point Conversion** | Floating-point features quantized to integers for hardware |
| 🔧 **Verilog Translation** | Trained decision trees manually converted to HDL modules |
| 🚀 **FPGA Deployment** | Full inference engine synthesized and deployed on Zynq board |
| 💡 **Real-Time Output** | Classification result displayed via LEDs, buzzer, and LCD |

> **Key Achievement:** The FPGA performs complete Alzheimer's/Healthy classification in real-time **without any processor or software** running during inference — pure hardware logic.

---

## 🏗 System Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                        ZYNQ FPGA BOARD                               │
│                                                                      │
│  ┌─────────────┐     ┌──────────────────────────────────────────┐    │
│  │   Switches  │────▶│           TOP-LEVEL CONTROLLER           │    │
│  │  (Feature   │     │                                          │    │
│  │  Selector)  │     │  ┌────────┐  ┌────────┐  ┌────────┐      │    │
│  └─────────────┘     │  │ Tree 1 │  │ Tree 2 │  │ Tree 3 │      │    │
│                      │  │ (tree1 │  │ (tree2 │  │ (tree3 │      │    │
│                      │  │  .v)   │  │  .v)   │  │  .v)   │      │    │
│                      │  └───┬────┘  └───┬────┘  └───┬────┘      │    │
│                      │      └───────────┼───────────┘           │    │
│                      │                  ▼                       │    │
│                      │      ┌─────────────────────┐             │    │
│                      │      │   Random Forest Vote│             │    │
│                      │      │  (random_forest.v)  │             │    │
│                      │      │  Majority Voting:   │             │    │
│                      │      │  2/3 trees agree    │             │    │
│                      │      └──────────┬──────────┘             │    │
│                      └─────────────────┼────────────────────────┘    │
│                                        ▼                             │
│            ┌───────────┐   ┌──────────────────┐   ┌─────────────┐    │
│            │   LEDs    │   │  16×2 LCD Display│   │   Buzzer    │    │
│            │ (Status)  │   │ "ALZHEIMER'S" or │   │  (Alert)    │    │
│            └───────────┘   │   "HEALTHY"      │   └─────────────┘    │
│                            └──────────────────┘                      │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Pipeline Workflow

```
 ┌─────────────────────────────────────────────────────────────────┐
 │                   OFFLINE — Python / Jupyter                    │
 │                                                                 │
 │  EEG (.set)  ──▶  MNE / SciPy  ──▶  Feature    ──▶  Random      │
 │   Files            Preprocessing     Extraction      Forest     │
 │                                                      Training   │
 │                                          │                ▼     │
 │                                          └──▶  StandardScaler   │
 │                                               Fixed-Point Conv  │
 └─────────────────────────────┬───────────────────────────────────┘
                               │  Trained thresholds → integers
                               ▼
 ┌─────────────────────────────────────────────────────────────────┐
 │                MANUAL TRANSLATION — Verilog HDL                 │
 │                                                                 │
 │   Decision Tree 1  ──▶  tree1.v   (nested if-else thresholds)   │
 │   Decision Tree 2  ──▶  tree2.v                                 │
 │   Decision Tree 3  ──▶  tree3.v                                 │
 │   Majority Voting  ──▶  random_forest.v                         │
 │   I/O Controller   ──▶  top.v                                   │
 └─────────────────────────────┬───────────────────────────────────┘
                               │
                               ▼
 ┌─────────────────────────────────────────────────────────────────┐
 │              SYNTHESIS & DEPLOYMENT — Vivado                    │
 │                                                                 │
 │   Synthesize  ──▶  Implement  ──▶  Generate  ──▶  Program       │
 │   (synth_1)        (impl_1)        Bitstream      Zynq Board    │
 └─────────────────────────────────────────────────────────────────┘
```

---

## 📡 EEG Feature Extraction

Five discriminative time-domain and frequency-domain features are extracted from EEG recordings:

| # | Feature | Domain | Description |
|---|---------|--------|-------------|
| 1 | **Mean Signal Value** | Time | Average amplitude of the EEG epoch |
| 2 | **Signal Variance** | Time | Statistical spread indicating neural volatility |
| 3 | **Alpha Band Power** | Frequency | 8–13 Hz — linked to relaxed wakefulness; reduced in AD |
| 4 | **Beta Band Power** | Frequency | 13–30 Hz — associated with active cognition |
| 5 | **Theta Band Power** | Frequency | 4–8 Hz — elevated theta is a known AD biomarker |

```python
# Feature extraction pipeline (simplified)
import mne, numpy as np
from scipy import signal

# Load EEG recording
raw = mne.io.read_raw_eeglab('recording.set', preload=True)
epochs = mne.Epochs(raw, ...)

# Frequency-domain features
freqs, psd = signal.welch(eeg_data, fs=sampling_rate)
alpha_power = np.mean(psd[(freqs >= 8)  & (freqs <= 13)])
beta_power  = np.mean(psd[(freqs >= 13) & (freqs <= 30)])
theta_power = np.mean(psd[(freqs >= 4)  & (freqs <= 8)])
```

---

## 🤖 Machine Learning Model

### Random Forest Classifier

A **3-tree Random Forest** was trained using Scikit-learn on the extracted EEG features:

```
Input: [mean, variance, alpha_power, beta_power, theta_power]
       (5 features per EEG sample)
          │
    ┌─────┴──────┐
    │            │  Fixed-point conversion:
    │ normalize  │  val_int = int(val * SCALE_FACTOR)
    │  (scaler)  │  → enables integer arithmetic in hardware
    └─────┬──────┘
          │
    ┌─────▼──────────────────────────────┐
    │         Random Forest              │
    │  ┌────────┐ ┌────────┐ ┌────────┐  │
    │  │ Tree 1 │ │ Tree 2 │ │ Tree 3 │  │
    │  │  vote  │ │  vote  │ │  vote  │  │
    │  └────┬───┘ └────┬───┘ └────┬───┘  │
    │       └──────────┼──────────┘      │
    │            Majority Vote           │
    │         (≥ 2 trees agree)          │
    └──────────────────┬─────────────────┘
                       │
             ┌─────────▼──────────┐
             │  0 = HEALTHY       │
             │  1 = ALZHEIMER'S   │
             └────────────────────┘
```

---

## 🔧 FPGA Hardware Design

### Verilog Modules

Each trained decision tree is implemented as a **combinational Verilog module** using nested `if-else` threshold comparisons on fixed-point integer inputs:

```verilog
// tree1.v — Decision Tree 1 (simplified structure)
module tree1 (
    input  [15:0] mean, variance, alpha, beta, theta,
    output reg    prediction
);
always @(*) begin
    if (theta > 16'd1843) begin          // theta threshold
        if (alpha < 16'd921) begin
            prediction = 1'b1;           // Alzheimer's
        end else begin
            prediction = 1'b0;           // Healthy
        end
    end else begin
        if (variance > 16'd2048) begin
            prediction = 1'b1;
        end else begin
            prediction = 1'b0;
        end
    end
end
endmodule
```

```verilog
// random_forest.v — Majority voting logic
module random_forest (
    input  [15:0] mean, variance, alpha, beta, theta,
    output reg    result
);
wire p1, p2, p3;
tree1 t1 (.mean(mean), .variance(variance), ...., .prediction(p1));
tree2 t2 (.mean(mean), .variance(variance), ...., .prediction(p2));
tree3 t3 (.mean(mean), .variance(variance), ...., .prediction(p3));

// Majority vote: at least 2 out of 3 trees must agree
always @(*) begin
    result = (p1 & p2) | (p2 & p3) | (p1 & p3);
end
endmodule
```

### Synthesis Results (Vivado)

| Resource | Used | Available | Utilization |
|----------|------|-----------|-------------|
| LUT | — | — | See `top_utilization_placed.rpt` |
| FF | — | — | See `top_utilization_placed.rpt` |
| IO | — | — | See `top_io_placed.rpt` |
| Timing | — | — | See `top_timing_summary_routed.rpt` |

> Full implementation reports are available in `HDL_Project/HDL_Project.runs/impl_1/`

---

## 💡 Output Peripherals

The top-level Verilog controller (`top.v`) integrates all hardware output interfaces:

```
┌──────────────────────────────────────────────────────┐
│                    top.v Controller                  │
│                                                      │
│  Input  ──▶  Switches (EEG sample selector)          │
│                                                      │
│  Output ──▶  LEDs      → Green: Healthy              │
│                           Red:   Alzheimer's         │
│         ──▶  Buzzer    → Alert on positive detection │
│         ──▶  LCD 16×2  → "ALZHEIMER'S DETECTED"      │
│                           or "HEALTHY PATIENT"       │
└──────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
EEG-Based-Alzheimer-s-Detection-on-Zynq-FPGA-Board/
│
├── 📓 HDL-Project-ML-Model.ipynb       ← Python ML pipeline (EEG → features → model)
│
├── 🎬 HDL_Project_Video.mp4            ← Live FPGA demo video
│
└── 📂 HDL_Project/
    │
    ├── HDL_Project.xpr                 ← Vivado project file
    │
    ├── 📂 HDL_Project.srcs/
    │   ├── sources_1/new/
    │   │   ├── top.v                   ← Top-level controller (I/O, LCD, buzzer)
    │   │   ├── random_forest.v         ← Majority voting logic
    │   │   ├── tree1.v                 ← Decision Tree 1 → Verilog
    │   │   ├── tree2.v                 ← Decision Tree 2 → Verilog
    │   │   └── tree3.v                 ← Decision Tree 3 → Verilog
    │   └── constrs_1/new/
    │       └── constraints.xdc         ← Pin assignment & timing constraints
    │
    ├── 📂 HDL_Project.runs/
    │   ├── synth_1/                    ← Synthesis outputs & reports
    │   └── impl_1/
    │       ├── top.bit                 ← ✅ Final bitstream (program to FPGA)
    │       ├── top_utilization_placed.rpt
    │       ├── top_timing_summary_routed.rpt
    │       └── top_power_routed.rpt
    │
    └── 📂 HDL_Project.hw/              ← Hardware handoff files
```

---

## 🚀 Getting Started

### Prerequisites

#### Software Requirements
- Python 3.8+
- Xilinx Vivado 2020.x or later
- Jupyter Notebook

#### Python Dependencies
```bash
pip install mne numpy scipy scikit-learn matplotlib jupyter
```

---

### Step 1 — Run the ML Pipeline

Open and execute the Jupyter notebook to reproduce the feature extraction and model training:

```bash
jupyter notebook HDL-Project-ML-Model.ipynb
```

This notebook will:
1. Load EEG `.set` files using MNE
2. Extract the 5 EEG features per sample
3. Normalize features using `StandardScaler`
4. Train the Random Forest classifier
5. Export fixed-point integer thresholds for Verilog

---

### Step 2 — Open in Vivado

```tcl
# Open the Vivado project
open_project HDL_Project/HDL_Project.xpr
```

Or launch Vivado GUI → **Open Project** → select `HDL_Project.xpr`

---

### Step 3 — Synthesize & Implement

```tcl
# In Vivado Tcl Console:
launch_runs synth_1
wait_on_run synth_1
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
```

Or use **Flow Navigator** → Run Synthesis → Run Implementation → Generate Bitstream

---

### Step 4 — Program the Zynq Board

1. Connect Zynq board via JTAG/USB
2. In Vivado: **Open Hardware Manager** → **Open Target** → **Auto Connect**
3. **Program Device** → select `impl_1/top.bit`
4. Use onboard **switches** to select EEG samples
5. Observe classification output on **LEDs**, **buzzer**, and **LCD display**

---

## ✅ Results & Validation

| Metric | Value |
|--------|-------|
| **Inference Method** | Pure combinational logic (no CPU) |
| **Prediction Latency** | Single clock cycle (combinational) |
| **Output Interfaces** | LEDs + Buzzer + 16×2 LCD |
| **Classification Classes** | Alzheimer's Disease / Healthy |
| **Voting Strategy** | Majority vote (≥ 2 of 3 trees) |
| **Feature Precision** | Fixed-point integer (normalized) |

---

## 🛠 Technical Stack

<div align="center">

| Category | Tools / Technologies |
|----------|---------------------|
| **Signal Processing** | Python, MNE, NumPy, SciPy |
| **Machine Learning** | Scikit-learn (Random Forest, StandardScaler) |
| **Hardware Description** | Verilog HDL |
| **FPGA Toolchain** | Xilinx Vivado Design Suite |
| **Target Platform** | Xilinx Zynq Edge FPGA Board |
| **Dataset Format** | EEGLAB `.set` files |
| **Development Notebook** | Jupyter Notebook |

</div>

---

## 📜 License

This project is licensed under the terms of the [MIT License](LICENSE).

---

<div align="center">

**Built with precision — from neurons to netlist.**

*EEG Signal Processing · Random Forest · Verilog HDL · Xilinx Zynq FPGA*

</div>
