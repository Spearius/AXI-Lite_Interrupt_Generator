# AXI4-Lite Interrupt Generator

## Overview  
This project implements a custom AXI4-Lite interrupt generator on the Digilent Zybo Z7-10. The programmable logic (PL) detects a rising-edge event and asserts a level-sensitive interrupt that remains active until cleared by software. The Zynq ARM processing system (PS) communicates with the peripheral through memory-mapped AXI registers and receives interrupts through the Generic Interrupt Controller (GIC).

A bare-metal C application in Vitis provides an interactive UART menu for enabling, disabling, generating, and clearing interrupts, reading registers, and managing an interrupt counter.

## Hardware/ Software Tools & Language Used  
-  Vivado 2023.1  
-    SystemVerilog Hardware Description Language (HDL)
-    Verilog Hardware Description Language (HDL)  
-  Vitis 2023.1  
-    C Programming Language  

## Hardware Used
-  ZYNQ - Zybo Z7-10 (7010 Development Board)

## Block Diagram

Below is the full block diagram. The interrupt generator's `int_out` signal connects to `IRQ_F2P[0:0]`. The next image displays the address mapping.

![Complete block design](images/Full_Block_Diagram.png)

![Address Editor](images/Address_Editor.png)

Below is the register mapping:  
| Offset | Register | Access | Function |
|---|---|---|---|
| `0x00` | FPGA_REV_REG | RO | Returns `0x52000004` |
| `0x04` | INT_EN_REG | RW | Bit 0 enables interrupt generation |
| `0x08` | INT_CLR_REG | W1C | Bit 0 issues a self-clearing interrupt clear command |
| `0x0C` | INT_STAT_REG | RO | Bit 0 reflects pending interrupt status |
| `0x10` | GEN_INT_REG | WO | Writing 1 to bit 0 generates an event |
| `0x14` | SW_RST_REG | WO | Writing 1 to bit 0 issues a software reset pulse |

## Behavioral Simulation Waveforms  
Below is the behavioral simulation ran in Vivado. This simulation demonstrates the following seven test cases:  

![Standalone simulation](images/Full_BehavioralSimulation_Waveform.png)

| Time (ns) | Test Case | Description |
|---|---|---|
| 0–100 | System reset | Reset held for five cycles |
| 100–220 | Interrupt enabled | Output asserts at 130 ns |
| 220–320 | Interrupt retention | Output remains high after input falls |
| 320–340 | Interrupt clear | Output clears at 330 ns |
| 340–440 | Interrupt disabled | No interrupt generated |
| 480–580 | Single-event detection | Held-high input does not retrigger after clear |
| 620–640 | New rising edge | Output asserts at 630 ns |
  
Below is the behavorial simulation to verify that the AXI testbench exercises register reads and writes, successful AXI responses, interrupt generation, and interrupt clearing:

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
  
## Resource Utilization and Timing
Below is the synthesis utilization report showing what this design uses in the FPGA:

![Synthesis utilization](images/Synthesis_Utilization_Report.png)

Below is the timing design summary which can tell us whether the FPGA circuit operates reliably at the 50MHz clock frequency:  

| Timing metric | Slack |
|---|---:|
| WNS | 14.518 ns |
| WHS | 0.007 ns |
| WPWS | 9.020 ns |
| TNS / THS / TPWS | 0.000 ns each |

All values show as positive and without and failing endpoints.

![Implementation timing](images/Implementation_Timing_Report.png)

## Vitis System
After creating the application and platform in Vitis, the initial hardware test confirmed that the Zynq PS received an interrupt from the programming logic, executed the ISR, and cleared the pending interrupt through the AXI register interface. Below are the outputs through Vitis Serial Terminal of the interactive menu and each command:

![Initial hardware test](images/Interrupt_Generator_Initial_Hardware_Test.png)

![Menu and initial register values](images/Vitis_Interactive_Menu.png)

### Interrupt generation and ISR  

![Interrupt generation](images/Vitis_Interrupt_Generation.png)  
The ISR incremented the count and cleared the interrupt after each request. The final status readback was zero with a count of three.

### Interrupt disable and counter reset  

![Interrupt disable and clear](images/Vitis_Interrupt_Disable_and_Clear.png)
Disabled interrupt requests did not produce an ISR message. The manual clear command was issued, and the software counter was subsequently reset to zero.  

### Menu recall

![Menu recall](images/Vitis_Menu_Recall.png)
The `h` command redisplayed the menu and the application continued waiting for keyboard input.  

The recorded tests demonstrate standalone edge detection, basic AXI transactions, hardware-to-software interrupt delivery, automatic clearing, and all seven interactive menu commands. Software reset is implemented and reads as zero, but its reset action was not independently demonstrated in the recorded tests. Manual clearing was exercised with no pending interrupt. These tests are not exhaustive AXI protocol verification.  
