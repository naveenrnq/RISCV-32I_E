CC = iverilog
VVP = vvp
SRC = src/top.v src/fetch.v src/decode.v src/execute.v src/data_memory.v src/write_back_cycle.v src/hazard.v src/alu.v src/control_unit.v src/reg_file.v src/inst_memory.v src/imm_extend.v src/mux2x1.v src/mux3x1.v src/mux4x1.v src/d_ff.v src/program_counter.v src/pc_increment.v src/data_Memory.v
TB = testbench/riscv_pipeline_tb.v
OUTPUT = riscv_pipeline

all: compile run

compile:
	$(CC) $(SRC) $(TB) -o $(OUTPUT)

run:
	$(VVP) $(OUTPUT)

clean:
	rm -f $(OUTPUT) *.vcd