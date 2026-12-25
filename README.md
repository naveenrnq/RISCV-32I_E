# RV32I 5-Stage Pipelined RISC-V Processor (Verilog)

A 32-bit RISC-V (RV32I) processor written from scratch in Verilog, built around the classic five-stage pipeline with full hazard handling: data forwarding, load-use stalls and branch and jump flushes. A self-checking testbench runs a test program through every implemented instruction and compares the result with a reference model.

![Language](https://img.shields.io/badge/HDL-Verilog-blue) ![ISA](https://img.shields.io/badge/ISA-RISC--V%20RV32I-orange) ![Pipeline](https://img.shields.io/badge/pipeline-5%20stage-green) ![Test](https://img.shields.io/badge/self--checking%20test-passing-brightgreen) ![Simulator](https://img.shields.io/badge/sim-Icarus%20Verilog-lightgrey)

## Architecture

```mermaid
flowchart LR
    IF["IF<br/>Fetch<br/>PC, instruction memory"] --> ID["ID<br/>Decode<br/>control unit, register file, immediates"]
    ID --> EX["EX<br/>Execute<br/>ALU, branch decision, target address"]
    EX --> MEM["MEM<br/>Memory<br/>data memory, byte and half-word access"]
    MEM --> WB["WB<br/>Write back<br/>result select"]
    WB -. "write to register file" .-> ID
    MEM -. "forward (10)" .-> EX
    WB -. "forward (01)" .-> EX
    EX -. "branch or jump target, flush" .-> IF
    HZ(["Hazard unit"]) -. "stall IF and ID, bubble in EX" .-> ID
```

| Stage | Module | What it does |
|---|---|---|
| Fetch | `fetch.v` | Program counter, PC + 4, next-PC select (PC + 4, branch or JAL target, JALR target), instruction memory, IF/ID register |
| Decode | `decode.v`, `control_unit.v`, `reg_file.v`, `imm_extend.v` | Decodes opcode, funct3 and funct7 into control signals, reads two source registers, builds I, S, B, U and J immediates, ID/EX register |
| Execute | `execute.v`, `alu.v` | Forwarding muxes, 16-operation ALU, branch decision, branch and jump targets, EX/MEM register |
| Memory | `memory_cycle.v`, `data_memory.v` | 1K-word data memory with byte, half-word and word stores and sign or zero extended loads, MEM/WB register |
| Write back | `write_back_cycle.v` | Selects the ALU result, load data or PC + 4 |
| Hazards | `hazard.v` | Forwarding from MEM and WB, one-cycle load-use stall, flush of the two wrong-path instructions on a taken branch or jump |

Branches and jumps are resolved in EX. The register file passes a value written in WB straight to a read in ID in the same cycle.

## Supported instructions

37 of the 40 RV32I base instructions are implemented and covered by the test program.

| Type | Instructions |
|---|---|
| R-type | `ADD` `SUB` `AND` `OR` `XOR` `SLL` `SRL` `SRA` `SLT` `SLTU` |
| I-type ALU | `ADDI` `ANDI` `ORI` `XORI` `SLLI` `SRLI` `SRAI` `SLTI` `SLTIU` |
| Loads | `LB` `LH` `LW` `LBU` `LHU` |
| Stores | `SB` `SH` `SW` |
| Branches | `BEQ` `BNE` `BLT` `BGE` `BLTU` `BGEU` |
| Jumps | `JAL` `JALR` |
| Upper immediate | `LUI` `AUIPC` |

`FENCE`, `ECALL` and `EBREAK` decode as no-ops.

## Simulation

Needs [Icarus Verilog](https://github.com/steveicarus/iverilog) (version 11 or newer).

```bash
make            # compile and run the testbench
make wave       # same, then open the waveform in GTKWave
```

or

```bash
bash scripts/run_simulation.sh
```

Expected output:

```
Program reached its end after 65 cycles
TEST PASSED: 32 registers and 16 memory words match
```

The test program in `inst_memory.v` has 56 instructions. It chains back-to-back dependent instructions (forwarding from MEM and WB), uses a load result in the very next instruction (load-use stall), stores and loads bytes and half words at different offsets, takes and skips branches, and jumps with JAL and JALR. At the end the testbench checks all 32 registers and the first 16 data memory words. Removing the stall, the flushes or the forwarding each makes the test fail.

## Waveform

![Pipeline waveform](docs/waveform.png)

The one-cycle stall is the load-use case: `lw x24` (0x5C) is in EX while `add x25, x24, x1` (0x60) waits in ID and the PC holds at 0x64. From the first branch at 0x8C on, each taken branch or jump flushes ID and EX for one cycle, so the skipped instructions never reach write back.

## Repository layout

```
src/
  riscv_pipeline.v      top level, connects the five stages and the hazard unit
  riscv_pipeline_tb.v   self-checking testbench
  riscv_defines.vh      opcode and ALU control codes
  fetch.v  decode.v  execute.v  memory_cycle.v  write_back_cycle.v
  control_unit.v  alu.v  reg_file.v  imm_extend.v  hazard.v
  inst_memory.v  data_memory.v  program_counter.v  pc_increment.v
  d_ff.v (parameterized pipeline register)  mux2x1.v  mux3x1.v  mux4x1.v
scripts/
  run_simulation.sh     compile and run with Icarus Verilog
docs/
  waveform.png
Makefile
```

## Author

**Naveen Pathak** · PhD student in mixed signal design, designing automated layouts of analog and digital circuits.
GitHub [@naveenrnq](https://github.com/naveenrnq)
