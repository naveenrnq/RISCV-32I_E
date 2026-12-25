// Opcodes and ALU control codes shared by the RV32I pipeline modules

`ifndef RISCV_DEFINES_VH
`define RISCV_DEFINES_VH

`define RTYPE      7'b011_0011
`define ITYPE      7'b001_0011
`define ITYPELOAD  7'b000_0011
`define STYPE      7'b010_0011
`define BTYPE      7'b110_0011
`define JTYPE      7'b110_1111
`define ITYPEJALR  7'b110_0111
`define UTYPE      7'b011_0111
`define UTYPEAUIPC 7'b001_0111

`define ADD  4'b0000
`define SUB  4'b0001
`define AND  4'b0010
`define OR   4'b0011
`define XOR  4'b0100
`define SLL  4'b0101
`define SRL  4'b0110
`define SRA  4'b0111
`define SLT  4'b1000
`define SLTU 4'b1001
`define BEQ  4'b1010
`define BNE  4'b1011
`define BLT  4'b1100
`define BGE  4'b1101
`define BLTU 4'b1110
`define BGEU 4'b1111

`endif
