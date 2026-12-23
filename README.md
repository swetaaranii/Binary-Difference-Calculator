<div align="center">

# Binary Difference Calculator

**Single-bit Half Subtractor implemented in Verilog HDL on the Vicharak Shrike Lite FPGA**

![HDL](https://img.shields.io/badge/HDL-Verilog-1f425f?style=flat-square)
![Board](https://img.shields.io/badge/Board-Vicharak%20Shrike%20Lite-2e7d32?style=flat-square)
![FPGA](https://img.shields.io/badge/FPGA-Renesas%20SLG47910-0d47a1?style=flat-square)
![Toolchain](https://img.shields.io/badge/Toolchain-Go%20Configure%20v6.56.002-546e7a?style=flat-square)
![Status](https://img.shields.io/badge/Verification-Hardware%20Verified-2ea44f?style=flat-square)

<br>

[Overview](#overview) &nbsp;•&nbsp;
[Logic Design](#logic-design) &nbsp;•&nbsp;
[Architecture](#architecture) &nbsp;•&nbsp;
[Hardware & Pinout](#hardware--pinout) &nbsp;•&nbsp;
[Verification](#verification) &nbsp;•&nbsp;
[Getting Started](#getting-started) &nbsp;•&nbsp;
[Contributors](#contributors)

</div>

---

## Overview

A purely combinational **1-bit Binary Difference Calculator (Half Subtractor)** synthesized for the **Renesas ForgeFPGA SLG47910** on the **Vicharak Shrike Lite** development board. It computes `A − B` in real time with zero clock dependency and zero inferred flip-flops, driving external indicator LEDs for the **Difference** and **Borrow** outputs.

Because Renesas ForgeFPGA bidirectional GPIO pads require explicit driver activation, the top-level module (`verilog_half_subtractor`) holds both output-enable signals (`diff_en` and `borrow_en`) continuously high (`1'b1`).

| Metric | Value |
| :--- | :--- |
| **Target Device** | Renesas ForgeFPGA `SLG47910 (BB)` + RP2040 MCU |
| **Top Module** | `verilog_half_subtractor` (`src/main.v`) |
| **Logic Utilization** | 2 / 1,120 LUT5s (0.18%) · 1 / 140 CLBs (0.71%) |
| **Sequential Elements** | 0 Flip-Flops |
| **I/O Usage** | 4 / 19 GPIOs (21.05%) at 3.3 V CMOS |
| **Verification** | 4/4 states passed in simulation & live hardware |

---

## Logic Design

### Boolean Equations

Derived from the truth table, where `A` is the minuend and `B` is the subtrahend:

* **Difference:** `D = A ⊕ B` *(outputs `1` when `A` and `B` are different)*
* **Borrow:** `Bo = A' · B` *(outputs `1` only when `A = 0` and `B = 1`)*

### Truth Table

| Case | `A` (`SW2`) | `B` (`SW1`) | Operation | Difference (`D`) | Borrow (`Bo`) | Hardware Output |
| :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| 1 | `0` | `0` | `0 − 0 = 0` | `0` | `0` | Both LEDs OFF |
| 2 | `0` | `1` | `0 − 1 = 1` *(borrow 1)* | `1` | `1` | Green & Red LEDs ON |
| 3 | `1` | `0` | `1 − 0 = 1` | `1` | `0` | Green LED ON |
| 4 | `1` | `1` | `1 − 1 = 0` | `0` | `0` | Both LEDs OFF |

<details>
<summary><strong>View RTL source (<code>src/main.v</code>)</strong></summary>

```verilog
(* top *) module verilog_half_subtractor (
    (* iopad_external_pin *) input  wire a,
    (* iopad_external_pin *) input  wire b,
    (* iopad_external_pin *) output wire diff,
    (* iopad_external_pin *) output wire diff_en,
    (* iopad_external_pin *) output wire borrow,
    (* iopad_external_pin *) output wire borrow_en
);
    // Permanently enable ForgeFPGA output pad drivers
    assign diff_en   = 1'b1;
    assign borrow_en = 1'b1;

    // Combinational Half Subtractor equations
    assign diff   = a ^ b;
    assign borrow = (~a) & b;
endmodule
```

</details>

---

## Architecture

Signal flow follows five stages: **Push Buttons → 3.3 V Input Conditioning → ForgeFPGA RTL → Current-Limited Outputs → Indicator LEDs**.

| System Block Diagram | Gate-Level Logic |
| :---: | :---: |
| <img src="images/block_diagram/BLOCK_DIAGRAM.jpeg" alt="Block Diagram" width="420"> | <img src="images/gate_level_logic_diagram.jpeg" alt="Gate-Level Logic Diagram" width="420"> |

<details>
<summary><strong>View state-by-state diagrams (all 4 input combinations)</strong></summary>

| Both OFF (`A = 0, B = 0`) | A OFF, B ON (`A = 0, B = 1`) |
| :---: | :---: |
| <img src="images/block_diagram/BOTH_OFF.jpeg" alt="Both OFF" width="380"> | <img src="images/block_diagram/A_OFF_B_ON.jpeg" alt="A OFF B ON" width="380"> |

| A ON, B OFF (`A = 1, B = 0`) | Both ON (`A = 1, B = 1`) |
| :---: | :---: |
| <img src="images/block_diagram/A_ON_B_OFF.jpeg" alt="A ON B OFF" width="380"> | <img src="images/block_diagram/BOTH_ON.jpeg" alt="Both ON" width="380"> |

</details>

---

## Hardware & Pinout

### Bill of Materials

| Component | Qty | Specification / Role |
| :--- | :---: | :--- |
| Vicharak Shrike Lite | 1 | Renesas ForgeFPGA `SLG47910` + RP2040 MCU |
| Tactile Push Buttons (SPST) | 2 | Active-high inputs `A` (`SW2`) and `B` (`SW1`) |
| 5 mm LEDs (Green, Red) | 2 | Green = `Difference (D)`, Red = `Borrow (Bo)` |
| 10 kΩ Resistors | 2 | Input pull-downs to GND (prevents floating pins) |
| 330 Ω Resistors | 2 | Series current-limiting resistors for LEDs |
| Breadboard, Jumpers, USB-C | 1 set | Interconnects, power, and RP2040 flashing |

### Verified GPIO Pinout

| Verilog Port | Board Pin | Direction | Connected Hardware | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `a` | `GPIO1_IN [PIN 14]` | Input | `SW2` + 10 kΩ pull-down | Minuend (`A`), active-high |
| `b` | `GPIO0_IN [PIN 13]` | Input | `SW1` + 10 kΩ pull-down | Subtrahend (`B`), active-high |
| `diff` | `GPIO7_OUT [PIN 20]` | Output | Green LED + 330 Ω | Paired with `diff_en = 1'b1` |
| `borrow` | `GPIO18_OUT [PIN 9]` | Output | Red LED + 330 Ω | Paired with `borrow_en = 1'b1` |

> [!IMPORTANT]
> **3.3 V Electrical Limits:** All external inputs must stay within `0–3.3 V`—never connect a `5 V` rail to the `SLG47910` GPIO pins. At `Vcc = 3.3 V`, resistor values limit steady-state currents to **0.33 mA** per pressed switch (`10 kΩ`), **~3.64 mA** for the Green LED (`Vf ≈ 2.1 V`), and **~4.55 mA** for the Red LED (`Vf ≈ 1.8 V`).

<details>
<summary><strong>View I/O Planner screenshots &amp; full export</strong></summary>

Full raw semicolon-delimited export: [`docs/pin_assignment.csv`](docs/pin_assignment.csv)

| Switches | On-Board Pins | External LEDs |
| :---: | :---: | :---: |
| <img src="images/pin_assignment/sw.png" alt="Switch Pinout" width="260"> | <img src="images/pin_assignment/onboard.png" alt="On-Board Pinout" width="260"> | <img src="images/pin_assignment/ext_led.png" alt="External LED Pinout" width="260"> |

</details>

---

## Repository Structure

```text
Binary-Difference-Calculator/
├── src/
│   └── main.v                         # Top-level RTL module (verilog_half_subtractor)
├── testbench/
│   └── half_subtractor_tb.v           # Exhaustive 4-state testbench (10 ns steps)
├── docs/
│   ├── half_subtractor.ffpga          # ForgeFPGA Workshop project file
│   └── pin_assignment.csv             # Raw I/O Planner pin assignment export
├── images/
│   ├── block_diagram/                 # System block diagram and 4 state diagrams
│   ├── hardware_setup/                # Breadboard test photos for all 4 input states
│   ├── pin_assignment/                # I/O Planner pin mapping screenshots
│   ├── gate_level_logic_diagram.jpeg  # Gate-level combinational schematic
│   └── simulation_waveform.png        # 0–40 ns simulation waveform capture
└── README.md
```

---

## Verification

### 1. Functional Simulation
Simulated on **EDA Playground** using [`testbench/half_subtractor_tb.v`](testbench/half_subtractor_tb.v) (`1ns / 1ps` timescale) across all four input vectors at `10 ns` intervals (`0–40 ns` total). All 4/4 states passed with `diff_en` and `borrow_en` continuously asserted high.

<p align="center">
  <img src="images/simulation_waveform.png" alt="Simulation Waveform" width="850">
</p>

### 2. Synthesis & Resource Utilization
Compiled in **Renesas Go Configure Software Hub `v6.56.002`** with **0 linter errors/warnings** and **0 synthesis errors/warnings** *(one informational PnR notice on `g_10_a_ibuf` did not affect bitstream generation or hardware behavior)*.

| Resource | Utilized | Available | Utilization |
| :--- | :---: | :---: | :---: |
| CLB LUT5s | 2 | 1,120 | 0.18% |
| Flip-Flops (CLB / IOB) | 0 | 1,120 / 736 | 0.00% |
| CLBs | 1 | 140 | 0.71% |
| GPIOs | 4 | 19 | 21.05% |
| RTL Ports (In / Out) | 2 / 4 *(incl. enables)* | — | — |
| PLLs / OSCs / 4k BRAMs | 0 | 1 / 1 / 8 | 0.00% |

### 3. Hardware Testing
Verified on the programmed Shrike Lite board across all four switch combinations (`SW1 = B`, `SW2 = A`), achieving a 100% match with simulation and the truth table:

| `A = 0, B = 0` *(Neither ON)*<br>`D = 0, Bo = 0` · Both LEDs OFF | `A = 0, B = 1` *(SW2 OFF, SW1 ON)*<br>`D = 1, Bo = 0` · Green ON |
| :---: | :---: |
| <img src="images/hardware_setup/neither_switch_on.jpeg" alt="Neither Switch ON" width="280"> | <img src="images/hardware_setup/sw1_on_sw2_off.jpeg" alt="SW1 ON SW2 OFF" width="280"> |

| `A = 1, B = 0` *(SW2 ON, SW1 OFF)*<br>`D = 1, Bo = 1` · Green & Red ON | `A = 1, B = 1` *(Both ON)*<br>`D = 0, Bo = 0` · Both LEDs OFF |
| :---: | :---: |
| <img src="images/hardware_setup/sw1_off_sw2_on.jpeg" alt="SW1 OFF SW2 ON" width="280"> | <img src="images/hardware_setup/both_switch_on.jpeg" alt="Both Switches ON" width="280"> |

---

## Getting Started

1. **Simulate:** Load [`src/main.v`](src/main.v) and [`testbench/half_subtractor_tb.v`](testbench/half_subtractor_tb.v) into [EDA Playground](https://www.edaplayground.com/) (or Icarus Verilog) and run with waveform viewing enabled.
2. **Synthesize & Generate Bitstream:** Open [`docs/half_subtractor.ffpga`](docs/half_subtractor.ffpga) in **Go Configure Software Hub** (`Develop → Forge FPGA`, target `SLG47910 (BB)`), then run **Synthesize** and **Generate Bitstream** to output `half_subtractor.bin`.
3. **Flash the Board:** Connect the Shrike Lite over USB-C, copy `half_subtractor.bin` into the active directory in **Thonny IDE** (MicroPython RP2040 interpreter), and run:
   ```python
   import shrike
   shrike.flash("half_subtractor.bin")
   ```

---

## Roadmap

* Add a borrow-in (`Bin`) input to upgrade the module to a **Full Subtractor**.
* Cascade into a **4-bit / 8-bit ripple-borrow subtractor** with two's-complement support and seven-segment display readout.
* Integrate with addition and bitwise operations into a compact FPGA **ALU**.

---

## Contributors

| Name | Role |
| :--- | :--- |
| [Sweta Rani](https://github.com/swetaaranii) | RTL Design & Verilog Coding |
| Avni Sinha | Simulation & Verification |
| Sushree Sangita Ray | Hardware Interfacing & Flashing |
| Ankita Priyadarshini | Hardware Testing & Documentation |

*Developed for **FPGA Programming for IoT (CSE 2596)** at the Department of CSE (IoT), ITER, Siksha ‘O’ Anusandhan (Deemed to be University), under the guidance of **Dr. Biswaranjan Swain** and **Dr. Anindita Chakraborty**.*

### References
* [Vicharak Shrike & Shrike Lite Documentation](https://vicharak-in.github.io/shrike/)
* [Vicharak Shrike GitHub Repository](https://github.com/vicharak-in/shrike)
* Renesas Electronics — *Go Configure Software Hub v6.56.002 & ForgeFPGA SLG47910 User Guide*

