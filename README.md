# RISC-V Pipeline Processor

This project implements a RISC-V pipeline processor in Verilog. The design follows a classic five-stage pipeline architecture, consisting of the following stages:

1. **Fetch**: This stage fetches instructions from memory based on the program counter.
2. **Decode**: This stage decodes the fetched instruction and reads the necessary register values from the register file.
3. **Execute**: This stage performs arithmetic and logical operations using the ALU and manages control signals for the next stages.
4. **Memory**: This stage handles read and write operations to the data memory based on the control signals from the execute stage.
5. **Write Back**: This stage writes the results back to the register file.

## Project Structure

The project is organized into the following directories:

- **src**: Contains the Verilog source files for the RISC-V pipeline processor.
  - `top.v`: Main module that instantiates all pipeline stages.
  - `fetch.v`: Implements the fetch stage.
  - `decode.v`: Implements the decode stage.
  - `execute.v`: Implements the execute stage.
  - `data_memory.v`: Models the data memory.
  - `write_back_cycle.v`: Manages the write-back stage.
  - `hazard.v`: Implements hazard detection logic.
  - `alu.v`: Implements the arithmetic logic unit (ALU).
  - `control_unit.v`: Generates control signals for the pipeline stages.
  - `reg_file.v`: Implements the register file.
  - `inst_memory.v`: Models the instruction memory.
  - `imm_extend.v`: Handles immediate value extension.
  - `mux2x1.v`: Implements a 2-to-1 multiplexer.
  - `mux3x1.v`: Implements a 3-to-1 multiplexer.
  - `mux4x1.v`: Implements a 4-to-1 multiplexer.
  - `d_ff.v`: Implements a D flip-flop.
  - `program_counter.v`: Implements the program counter.
  - `pc_increment.v`: Increments the program counter.
  - `data_Memory.v`: Models the data memory.

- **testbench**: Contains the testbench for the RISC-V pipeline processor.
  - `riscv_pipeline_tb.v`: Provides stimulus and checks outputs to verify the design.

- **scripts**: Contains scripts for automation.
  - `run_simulation.sh`: Automates the simulation process.

- **Makefile**: Contains build instructions for the project.

## Setup Instructions

1. Clone the repository to your local machine.
2. Navigate to the project directory.
3. Use the provided Makefile to compile the Verilog files and run the simulation.

## Usage

To run the simulation, execute the following command in the terminal:

```bash
make run
```

This will compile the Verilog files and execute the testbench, providing output for verification.

## Details

This implementation adheres to the RISC-V architecture specifications and includes features such as hazard detection and immediate value handling. The design is modular, allowing for easy modifications and extensions.