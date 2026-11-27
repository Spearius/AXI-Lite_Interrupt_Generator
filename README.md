# AXI4-Lite Interrupt Generator

**ECE 520/L — System-on-Chip Design, Lab 5**  
**Author:** Roberto Cuestas

## Overview

This project implements a custom AXI4-Lite interrupt generator on the Digilent Zybo Z7-10. The programmable logic (PL) detects a rising-edge event and asserts a level-sensitive interrupt that remains active until cleared by software. The Zynq ARM processing system (PS) communicates with the peripheral through memory-mapped AXI registers and receives interrupts through the Generic Interrupt Controller (GIC).

A bare-metal C application in Vitis provides an interactive UART menu for enabling, disabling, generating, and clearing interrupts, reading registers, and managing an interrupt counter.

## Development environment

| Parameter | Value |
|---|---|
| Board | Digilent Zybo Z7-10 |
| Device | XC7Z010-1CLG400 |
| Tools | Vivado 2023.1, Vitis 2023.1 |
| Languages | SystemVerilog, Verilog, C |
| AXI clock | 50 MHz |
| Interface | AXI4-Lite, 32-bit data |
| Base address | `0x43C00000` |
| Address segment | 64 KiB (`0x43C00000–0x43C0FFFF`) |
| Interrupt ID | 61 |
| UART | 115200 baud |

## Hardware architecture

The Zynq PS accesses the custom peripheral through its M_AXI_GP0 interface and an AXI Interconnect. The interrupt generator's `int_out` signal connects to `IRQ_F2P[0:0]`. The PS supplies the clock and reset infrastructure.

![Complete block design](images/Full_Block_Diagram.png)

### Address mapping

![Address Editor](images/Address_Editor.png)

### Register map

| Offset | Register | Access | Function |
|---|---|---|---|
| `0x00` | FPGA_REV_REG | RO | Returns `0x52000004` |
| `0x04` | INT_EN_REG | RW | Bit 0 enables interrupt generation |
| `0x08` | INT_CLR_REG | W1C | Bit 0 issues a self-clearing interrupt clear command |
| `0x0C` | INT_STAT_REG | RO | Bit 0 reflects pending interrupt status |
| `0x10` | GEN_INT_REG | WO | Writing 1 to bit 0 generates an event |
| `0x14` | SW_RST_REG | WO | Writing 1 to bit 0 issues a software reset pulse |

Unused register addresses and reserved bits read as zero. The generated AXI template retains internal storage for some unused bits, which do not affect the peripheral's functional outputs.

## Standalone interrupt generator verification

The SystemVerilog design uses a delayed copy of the input to detect rising edges. A synchronous active-high reset clears the output, and the interrupt remains asserted until cleared. The testbench verifies the following seven cases; its error counter remained zero.

![Standalone simulation](images/Full_BehavioralSimulation_Waveform.png)

| Time (ns) | Test | Observed result |
|---|---|---|
| 0–100 | System reset | Reset held for five cycles |
| 100–220 | Interrupt enabled | Output asserts at 130 ns |
| 220–320 | Interrupt retention | Output remains high after input falls |
| 320–340 | Interrupt clear | Output clears at 330 ns |
| 340–440 | Interrupt disabled | No interrupt generated |
| 480–580 | Single-event detection | Held-high input does not retrigger after clear |
| 620–640 | New rising edge | Output asserts at 630 ns |

## AXI4-Lite verification

The AXI testbench exercises register reads and writes, successful AXI responses, interrupt generation, and interrupt clearing.

![AXI simulation](images/AXI_Interrupt_Generator_Waveform.png)

| Approximate time (ns) | Transaction |
|---|---|
| 0–90 | Hardware reset |
| 210–270 | Read FPGA revision (`0x00`) |
| 290–350 | Enable interrupt (`0x04`) |
| 370–430 | Read interrupt enable (`0x04`) |
| 450–510 | Generate interrupt (`0x10`) |
| 530–590 | Read interrupt status (`0x0C`) |
| 610–670 | Clear interrupt (`0x08`) |

The interrupt output asserts around 510 ns and clears around 670 ns. The read and write responses show `00` (OKAY).

## FPGA resource utilization and timing

The synthesis report for the integrated design shows:

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 356 | 17,600 | 2.02% |
| Slice registers | 401 | 35,200 | 1.14% |
| LUTs as logic | 321 | 17,600 | 1.82% |
| LUTs as memory (shift registers) | 35 | 6,000 | 0.58% |

![Synthesis utilization](images/Synthesis_Utilization_Report.png)

| Timing metric | Slack |
|---|---:|
| WNS | 14.518 ns |
| WHS | 0.007 ns |
| WPWS | 9.020 ns |
| TNS / THS / TPWS | 0.000 ns each |

All user-specified timing constraints were met, with zero failing endpoints.

![Implementation timing](images/Implementation_Timing_Report.png)

## Vitis hardware verification

The initial hardware test confirmed that the Zynq PS received an interrupt from the PL, executed the ISR, and cleared the pending interrupt through the AXI register interface.

![Initial hardware test](images/Interrupt_Generator_Initial_Hardware_Test.png)

### Interactive software menu

| Key | Operation |
|---|---|
| `1` | Generate interrupt |
| `2` | Enable interrupts |
| `3` | Disable interrupts |
| `4` | Issue interrupt clear command |
| `5` | Read registers and interrupt count |
| `6` | Clear interrupt counter |
| `h` | Display menu |

![Menu and initial register values](images/Vitis_Interactive_Menu.png)

### Interrupt generation and ISR

Three consecutive enabled interrupt requests were serviced successfully. The ISR incremented the count and cleared the interrupt after each request. The final status readback was zero with a count of three.

![Interrupt generation](images/Vitis_Interrupt_Generation.png)

### Interrupt disable and counter reset

Disabled interrupt requests did not produce an ISR message. The manual clear command was issued, and the software counter was subsequently reset to zero.

![Interrupt disable and clear](images/Vitis_Interrupt_Disable_and_Clear.png)

### Menu recall

The `h` command redisplayed the menu and the application continued waiting for keyboard input.

![Menu recall](images/Vitis_Menu_Recall.png)

## Verification scope

The recorded tests demonstrate standalone edge detection, basic AXI transactions, hardware-to-software interrupt delivery, automatic clearing, and all seven interactive menu commands. Software reset is implemented and reads as zero, but its reset action was not independently demonstrated in the recorded tests. Manual clearing was exercised with no pending interrupt. These tests are not exhaustive AXI protocol verification.

## Project organization

The intended source layout separates the RTL, simulation testbenches, packaged IP, Vivado recreation files, Vitis application, and screenshots into `src/`, `sim/`, `ip_repo/`, `vivado/`, `vitis/`, and `images/`.

## Acknowledgments

Based on the ECE 520/L Fall 2026 Interrupt Generator laboratory assignment by Aaron Nanas. The AXI peripheral uses the Vivado-generated AXI4-Lite template and course-provided verification examples.
