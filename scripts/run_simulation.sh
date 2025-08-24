#!/bin/bash

# This script automates the simulation process for the RISC-V pipeline processor.

# Define the source directory
SRC_DIR="../src"

# Define the testbench directory
TB_DIR="../testbench"

# Define the output directory for the simulation
OUTPUT_DIR="."

# Compile the Verilog files
iverilog -o ${OUTPUT_DIR}/riscv_pipeline_sim ${SRC_DIR}/*.v ${TB_DIR}/riscv_pipeline_tb.v

# Run the simulation
vvp ${OUTPUT_DIR}/riscv_pipeline_sim

# Clean up the output files
rm ${OUTPUT_DIR}/riscv_pipeline_sim