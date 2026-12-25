#!/bin/bash
# Compiles and runs the RV32I pipeline testbench with Icarus Verilog.
# Run from anywhere: bash scripts/run_simulation.sh

set -e
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

iverilog -g2012 -I src -o riscv_pipeline_sim src/*.v
vvp -n riscv_pipeline_sim

rm -f riscv_pipeline_sim
