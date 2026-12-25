# RV32I 5-Stage Pipelined RISC-V Processor (Verilog)

A 32-bit RISC-V (RV32I) processor written from scratch in Verilog, built around the classic five-stage pipeline with data forwarding between stages.

![Language](https://img.shields.io/badge/HDL-Verilog-blue) ![ISA](https://img.shields.io/badge/ISA-RISC--V%20RV32I-orange) ![Pipeline](https://img.shields.io/badge/pipeline-5%20stage-green) ![Status](https://img.shields.io/badge/status-in%20progress-yellow)

## Architecture

```mermaid
flowchart LR
    IF["IF<br/>Fetch<br/>PC, instruction memory"] --> ID["ID<br/>Decode<br/>control unit, register file, immediates"]
    ID --> EX["EX<br/>Execute<br/>ALU, branch compare, target address"]
    EX --> MEM["MEM<br/>Memory<br/>data memory, byte and half-word access"]
    MEM --> WB["WB<br/>Write back<br/>result select"]
    WB -. "write to register file" .-> ID
    MEM -. "forward (2'b10)" .-> EX
    WB -. "forward (2'b01)" .-> EX
```

| Stage | Module | What it does |
|---|---|---|
| Fetch | `fetch.v` | Program counter, PC + 4, next-PC select (PC + 4, branch or jump target, JALR target), instruction memory read |
| Decode | `decode.v`, `control_unit.v`, `reg_file.v`, `imm_extend.v` | Decodes opcode, funct3 and funct7 into control signals, reads two source registers, builds I, S, B, U and J immediates |
| Execute | `execute.v`, `alu.v` | 16-operation ALU, branch condition check, branch and jump target address |
| Memory | `data_memory.v` | 1K-word data memory with byte, half-word and word stores and loads |
| Write back | `write_back_cycle.v` | Selects the ALU result, load data or PC + 4 to write back |
| Hazards | `hazard.v` | Forwards results from the MEM and WB stages to both ALU inputs (x0 excluded) |

## Supported instructions

The control unit decodes 37 of the 40 RV32I base instructions.

| Type | Instructions |
|---|---|
| R-type | `ADD` `SUB` `AND` `OR` `XOR` `SLL` `SRL` `SRA` `SLT` `SLTU` |
| I-type ALU | `ADDI` `ANDI` `ORI` `XORI` `SLLI` `SRLI` `SRAI` `SLTI` `SLTIU` |
| Loads | `LB` `LH` `LW` `LBU` `LHU` |
| Stores | `SB` `SH` `SW` |
| Branches | `BEQ` `BNE` `BLT` `BGE` `BLTU` `BGEU` |
| Jumps | `JAL` `JALR` |
| Upper immediate | `LUI` `AUIPC` |

`FENCE`, `ECALL` and `EBREAK` are not implemented.

## Repository layout

```
src/
  riscv_pipeline.v      single-file version of the whole design, top module riscv_pipeline
  riscv_pipeline_tb.v   testbench skeleton (clock, reset, result monitor)
  fetch.v  decode.v  execute.v  data_memory.v  write_back_cycle.v
  control_unit.v  alu.v  reg_file.v  imm_extend.v  hazard.v
  inst_memory.v  program_counter.v  pc_increment.v  d_ff.v
  mux2x1.v  mux3x1.v  mux4x1.v
scripts/
  run_simulation.sh     Icarus Verilog compile and run script
Makefile
```

The instruction memory (`inst_memory.v`) is preloaded with a short branch test program (BEQ, BNE, BLT, BGE, BLTU, BGEU), and the data memory is preloaded with test words.

## Simulation

The design targets [Icarus Verilog](https://github.com/steveicarus/iverilog). Once the memory stage wrapper below is in place, it builds and runs with:

```bash
iverilog -g2012 -o riscv_pipeline src/riscv_pipeline.v src/riscv_pipeline_tb.v
vvp riscv_pipeline
```

## Status and roadmap

All stage and datapath modules are written. Work in progress:

- [ ] Memory stage wrapper that connects `data_memory` to the MEM/WB pipeline registers in the top level
- [ ] Full-width pipeline registers between stages
- [ ] Load-use stall and branch flush logic in the hazard unit
- [ ] Self-checking testbench with a test program and expected register values
- [ ] Waveform screenshots and results

## Author

**Naveen Pathak** · PhD student in mixed signal design, designing automated layouts of analog and digital circuits.
GitHub [@naveenrnq](https://github.com/naveenrnq)
