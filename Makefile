CC     = iverilog
VVP    = vvp
CFLAGS = -g2012 -I src
SRC    = $(filter-out src/riscv_pipeline_tb.v, $(wildcard src/*.v))
TB     = src/riscv_pipeline_tb.v
OUTPUT = riscv_pipeline

all: compile run

compile:
	$(CC) $(CFLAGS) $(SRC) $(TB) -o $(OUTPUT)

run:
	$(VVP) -n $(OUTPUT)

wave: all
	gtkwave riscv_pipeline.vcd

clean:
	rm -f $(OUTPUT) *.vcd

.PHONY: all compile run wave clean
