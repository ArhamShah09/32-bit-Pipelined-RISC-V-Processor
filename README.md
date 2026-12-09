# 32-bit Pipelined RISC-V Processor

## Overview
Designed and simulated a 32-bit RISC-V processor using Verilog HDL, implementing a five-stage instruction pipeline.

## Architecture
The processor uses five stages:
1. Instruction Fetch (IF)
2. Instruction Decode (ID)
3. Execute (EX)
4. Memory Access (MEM)
5. Write Back (WB)

## Features
- ALU and register file
- Instruction and data memory
- Immediate generation and instruction decoding
- Pipeline registers between stages
- Data forwarding
- Load-use hazard detection and stalling
- Branch control logic

## Tools Used
- Verilog HDL
- Icarus Verilog
- GTKWave
- Yosys

## Verification
- Simulation completed successfully.
- Tested arithmetic operations and register dependencies.
- Tested memory read/write operations.
- Tested pipeline forwarding and load-use handling.

## Synthesis
Synthesised using Yosys. See `synthesis_report.txt` for the synthesis statistics.

## Project Status
Simulation and synthesis completed.
