<div align="center">

# ⚡ Systolic Matrix-Multiplication Accelerator
### RTL Design · APB4 Slave · SystemVerilog Verification

*Digital Design & Logic Synthesis — Ben-Gurion University of the Negev*

![Verilog](https://img.shields.io/badge/RTL-Verilog--2005-blue?style=for-the-badge)
![SystemVerilog](https://img.shields.io/badge/Verification-SystemVerilog-orange?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/Simulator-QuestaSim-purple?style=for-the-badge)
![APB4](https://img.shields.io/badge/Bus-AMBA%20APB4-green?style=for-the-badge)
![HDL Designer](https://img.shields.io/badge/Flow-HDL%20Designer-lightgrey?style=for-the-badge)

</div>

---

## 📖 Overview

A hardware accelerator that computes a **biased matrix multiplication**

```
D = A × B + C
```

with **A** (n×k), **B** (k×m), and an optional bias **C** (n×m) read from an on-chip scratchpad.
The accelerator is built from an array of multiply-accumulate **Processing Elements (PEs)** arranged as a **systolic array**, so every input element enters the design **once** and is reused in all the operations that need it — minimizing data movement between main memory and the accelerator.

The project has two parts:

| Part | Goal |
|------|------|
| **1 · Design** | Parameterized, synthesizable RTL (`matmul.v`, Verilog-2005) with an APB4 slave interface, systolic compute core and scratchpad. |
| **2 · Verification** | A complete SystemVerilog verification environment: stimulus, checker/assertions, functional coverage, golden-model comparison, and code coverage. |

---

## 🧠 Why a systolic array?

General-purpose CPUs are limited by memory bandwidth and a small register file when multiplying matrices. A systolic array pumps data rhythmically through a grid of PEs so a single memory fetch feeds many computations.

<p align="center">
  <img src="assets/systolic-principle.png" width="620" alt="Basic principle of a systolic system"><br>
  <em>Basic principle of a systolic system — one memory access feeds many PEs (H.T. Kung, “Why Systolic Architectures?”, 1982).</em>
</p>

In the array below, operands of **A** stream in from the left and operands of **B** from the top, skewed in time. On the first compute cycle only `PE(1,1)` is active; on the second, `PE(1,1)`, `PE(2,1)` and `PE(1,2)` receive data, and so on until the wavefront covers the whole grid.

<p align="center">
  <img src="assets/systolic-pe-array.png" width="520" alt="Processing elements in a systolic matrix topology"><br>
  <em>Processing Elements in a systolic matrix topology.</em>
</p>

---

## 🏗️ System context

The accelerator sits behind an AHB→APB bridge. The CPU moves operands from main memory over AHB, the bridge converts them into APB transactions, and an **APB slave** inside the design turns those into register reads/writes. Results are stored in a design-owned **scratchpad (SP)** that the CPU can read back over APB.

<p align="center">
  <img src="assets/soc-overview.png" width="560" alt="SoC overview: CPU, main memory, AHB bus, AHB to APB bridge, APB slave, MATMUL calc and scratchpad"><br>
  <em>SoC overview — CPU, main memory, AHB, AHB-to-APB bridge, and the MATMUL block (APB slave + calculator + scratchpad).</em>
</p>

---

## ✅ Design requirements

- **Reconfigurable dimensions** — `n`, `k`, `m` ≤ 4 (bounded by `MAX_DIM`), selected at run time via the control register
- **Each data element enters the design only once** and is reused for all relevant operations
- **Holds / reuses intermediate results** (accumulation inside the PEs, previous results via the scratchpad)
- **Signed overflow / underflow detection** per output cell, reported in a flags register
- **Error reporting over APB** through `pslverr_o` (e.g. writing while the design is busy)
- **Biased or unbiased operation** — bias `C` is read from a selectable scratchpad target
- **Fully parameterized** — must compile and work for every legal parameter combination
- **Expected latency** of roughly `n·k·m` cycles (finding the true lower bound is part of the assignment)

### Parameters

| Parameter | Values | Description | Constraint |
|-----------|--------|-------------|------------|
| `DATA_WIDTH` (DW) | 8, 16, 32 | Bit-width of a single matrix element | DW ≤ BW / 2 |
| `BUS_WIDTH` (BW) | 16, 32, 64 | APB data bus width | BW % DW = 0 |
| `ADDR_WIDTH` (AW) | 16, 24, 32 | APB address-space width | – |
| `SP_NTARGETS` (SPN) | 1, 2, 4 | Number of addressable targets in the scratchpad | – |

The maximum matrix dimension follows directly from the parameters:

```
MAX_DIM = BUS_WIDTH / DATA_WIDTH
```

---

## 🔌 Top-level interface

| Signal | Dir | Width | Description |
|--------|-----|-------|-------------|
| `clk_i` | in | 1 | Clock |
| `rst_ni` | in | 1 | Active-low reset |
| `psel_i` | in | 1 | APB select |
| `penable_i` | in | 1 | APB enable |
| `pwrite_i` | in | 1 | APB write enable |
| `pstrb_i` | in | `MAX_DIM` | APB write strobe |
| `pwdata_i` | in | `BUS_WIDTH` | APB write data |
| `paddr_i` | in | `ADDR_WIDTH` | APB address |
| `pready_o` | out | 1 | APB slave ready |
| `pslverr_o` | out | 1 | APB slave error |
| `prdata_o` | out | `BUS_WIDTH` | APB read data |
| `busy_o` | out | 1 | Design is busy and cannot be written |

---

## 🗺️ Register map

| Register | Address | Access | Notes |
|----------|---------|--------|-------|
| **Control** | `0` | RW | 16 bits, bit-fields below |
| **Operand A** | `4` | RW | Element-addressable (extra address bits at `paddr[5+: log2(MAX_DIM)]`) |
| **Operand B** | `8` | RW | Same sub-addressing scheme as A |
| **Flags** | `12` | RO | One over/underflow flag per output cell (`MAX_DIM²` bits) |
| **Scratchpad** | `16 + (SPN·4)` | RO from APB | Writable only by the design; sub-addressed with `paddr[5+: 2·log2(MAX_DIM)]` |

### Control register (address 0)

| Bits | Field | Description |
|------|-------|-------------|
| `0` | **Start** | Starts the computation; stays high during operation and is cleared by the design on completion. Writes while set raise `pslverr_o`. |
| `1` | **Mode** | `1` = biased operation (`D = A×B + C`) |
| `3:2` | **Write target** | Destination slot inside the scratchpad |
| `5:4` | **Read target** | Scratchpad source for the bias (used only when Mode = 1) |
| `7:6` | **Dataflow type** | `0` none · `1` output-static · `2` weight-static · `3` other (read-only) |
| `9:8` | **Dim N** | Rows of A and of the output |
| `11:10` | **Dim K** | Columns of A / rows of B |
| `13:12` | **Dim M** | Columns of B and of the output |
| `14` | **Reload A** | Reload operand A after completion (buffered designs) |
| `15` | **Reload B** | Reload operand B after completion (buffered designs) |

---

## 🧪 Verification environment

The second half of the project is a **self-checking, coverage-driven** SystemVerilog testbench built around a single interface that connects every component to the DUT.

```mermaid
flowchart LR
    subgraph TB["matmul_tb.sv — top-level testbench"]
        direction TB
        STIM["<b>Stimulus</b><br/>matmul_stimulus.sv<br/>custom APB master"]
        INTF(["<b>Interface</b><br/>matmul_intf.sv"])
        CHK["<b>Checker</b><br/>matmul_checker.sv<br/>assertions"]
        COV["<b>Coverage</b><br/>matmul_coverage.sv<br/>covergroups"]
        GOLD["<b>Golden model</b><br/>matmul_golden.sv"]
    end
    DUT[["<b>DUT</b><br/>matmul.v<br/>APB slave · PE array · scratchpad"]]

    STIM --> INTF
    INTF <--> DUT
    INTF --> CHK
    INTF --> COV
    INTF --> GOLD
```

| Component | File | Role |
|-----------|------|------|
| **Stimulus** | `matmul_stimulus.sv` | Custom APB master driving *standard* and *extreme* scenarios (legal configs, boundary dimensions, overflow-prone values, illegal accesses while busy) |
| **Interface** | `matmul_intf.sv` | Bundles all APB signals plus `busy_o`; shared by every TB module and the DUT |
| **Checker** | `matmul_checker.sv` | Assertions and functional checks, documented in a *Condition / Event / Expected Result / Scenario* table |
| **Coverage** | `matmul_coverage.sv` | Covergroups, documented in a *Function / Event / Cover Point / Bins / Scenario* table |
| **Golden model** | `matmul_golden.sv` | Independent reference implementation that DUT results are compared against |
| **Top TB** | `matmul_tb.sv` | Instantiates the DUT, interface, and all TB modules |

### What gets verified

- ✔️ APB read/write access to every register and scratchpad address
- ✔️ Matrix multiplication across all legal `n`, `k`, `m` combinations, biased and unbiased
- ✔️ Signed overflow / underflow detection and flag correctness
- ✔️ `pslverr_o` behaviour — writes during operation, invalid accesses
- ✔️ `busy_o` behaviour across the full start → done sequence
- ✔️ DUT-vs-golden-model result comparison
- ✔️ Functional coverage **and** all code-coverage metrics (statement, branch, condition, expression, FSM, toggle) in QuestaSim
- ✔️ Zero warnings from the formal / design-checker run (DO-254 + RMM policy)

<!--
════════════════════════════════════════════════
 ADD YOUR OWN RESULTS HERE (uncomment and edit)
════════════════════════════════════════════════

## 📊 Results

| Metric | Result |
|--------|--------|
| Functional coverage | XX % |
| Statement coverage  | XX % |
| Branch coverage     | XX % |
| Toggle coverage     | XX % |
| Golden-model mismatches | 0 |
| Design-checker warnings | 0 |

![Coverage report](assets/coverage-report.png)
-->

---

## 📁 Repository structure

```
.
├── hdl/                    # RTL sources
│   └── matmul.v            # Top-level, Verilog-2005
├── tb/                     # SystemVerilog verification environment
│   ├── matmul_intf.sv
│   ├── matmul_stimulus.sv
│   ├── matmul_checker.sv
│   ├── matmul_coverage.sv
│   ├── matmul_golden.sv
│   └── matmul_tb.sv
├── docs/                   # Design document & verification guide (PDF)
└── assets/                 # Figures used in this README
```

> Adjust the tree to match your actual repository layout.

---

## 🛠️ Tools

- **HDL Designer** — project, block diagrams, design-checker (DO-254 + RMM ruleset)
- **QuestaSim** — simulation, assertions, functional & code coverage
- **AMBA APB4** — bus protocol (`PPROT` ignored)

---

## 🙏 Credits

Project specification by **Mike Pines**, *Digital Design & Logic Synthesis*, Ben-Gurion University of the Negev. Systolic-array figure from H.T. Kung, *“Why Systolic Architectures?”*, IEEE Computer, 1982.
