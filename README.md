# Single-Cycle MIPS Processor Design and Simulation

## Overview

This project implements a single-cycle MIPS processor using VHDL. The processor was designed and simulated as part of the Introduction to Computer Architecture course.

The design supports instruction fetch, decode, execution, memory access, and writeback stages. The processor behavior was verified using waveform simulation in Quartus/ModelSim.

---

## Team Members

* Aaisha Nadeem
* Arfa Riaz
* Qurat ul Ain

---

## Main Modules

* `MIPS.vhd` — Top-level integration module
* `fetch.vhd` — Program Counter and Instruction Memory
* `control.vhd` — Main Control Unit
* `decode.vhd` — Instruction field extraction and sign extension
* `execute.vhd` — ALU and branch decision logic
* `memory.vhd` — Data Memory
* `writeback.vhd` — Register File and writeback logic
* `MIPS_tb.vhd` — Testbench for simulation

---

## Supported Instructions

* `add`
* `sub`
* `addi`
* `lw`
* `sw`
* `beq`
* `jump`
* `and`
* `or`
* `slt`
* `sll`
* `srl`
* `bne`
* `others`

---

## Processor Flow

```text
Instruction Fetch
        ↓
Instruction Decode
        ↓
Execute / ALU
        ↓
Memory Access
        ↓
Writeback
```

---

## Features

* 32-bit MIPS instruction processing
* Program Counter update logic
* Instruction memory
* Register file
* ALU operations
* Branch and jump handling
* Data memory read/write
* Control signal generation
* Waveform-based verification

---

## Tools Used

* VHDL
* Intel Quartus Prime
* ModelSim 
* Waveform simulation

---

## Simulation

The processor was tested using a VHDL testbench and waveform visualization. The waveform output verifies:

* Program Counter updates
* Instruction fetch
* Register reads
* ALU results
* Memory read/write operations
* Branch and jump control signals
* Register writeback

---

## Screenshots

Inside Report.pdf

---

## Author

Arfa Riaz
BS Computer Science
COMSATS University Islamabad, Lahore Campus
