// Instruction memory: 1K words, read combinationally with the word address
// pc[11:2]. Preloaded with a self-checking test program that uses all 37
// implemented RV32I instructions (see src/riscv_pipeline_tb.v).
module inst_memory (
    input  wire [31:0] inst_addr,
    output wire [31:0] inst
);

    reg [31:0] inst_mem [0:1023];
    integer i;

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            inst_mem[i] = 32'h0000_0013; // nop (addi x0, x0, 0)

        inst_mem[0] = 32'h00500093; // addi x1, x0, 5
        inst_mem[1] = 32'h00A00113; // addi x2, x0, 10
        inst_mem[2] = 32'h002081B3; // add x3, x1, x2
        inst_mem[3] = 32'h40110233; // sub x4, x2, x1
        inst_mem[4] = 32'h0020F2B3; // and x5, x1, x2
        inst_mem[5] = 32'h0020E333; // or x6, x1, x2
        inst_mem[6] = 32'h0020C3B3; // xor x7, x1, x2
        inst_mem[7] = 32'h00109433; // sll x8, x1, x1
        inst_mem[8] = 32'hFF000493; // addi x9, x0, -16
        inst_mem[9] = 32'h4014D533; // sra x10, x9, x1
        inst_mem[10] = 32'h0014D5B3; // srl x11, x9, x1
        inst_mem[11] = 32'h0014A633; // slt x12, x9, x1
        inst_mem[12] = 32'h0014B6B3; // sltu x13, x9, x1
        inst_mem[13] = 32'h00617713; // andi x14, x2, 6
        inst_mem[14] = 32'h0300E793; // ori x15, x1, 0x30
        inst_mem[15] = 32'hFFF0C813; // xori x16, x1, -1
        inst_mem[16] = 32'h00309893; // slli x17, x1, 3
        inst_mem[17] = 32'h01C4D913; // srli x18, x9, 28
        inst_mem[18] = 32'h4024D993; // srai x19, x9, 2
        inst_mem[19] = 32'h0004AA13; // slti x20, x9, 0
        inst_mem[20] = 32'h0030BA93; // sltiu x21, x1, 3
        inst_mem[21] = 32'h12345B37; // lui x22, 0x12345
        inst_mem[22] = 32'h00001B97; // auipc x23, 1
        inst_mem[23] = 32'h00802C03; // lw x24, 8(x0)
        inst_mem[24] = 32'h001C0CB3; // add x25, x24, x1
        inst_mem[25] = 32'h00C00D03; // lb x26, 12(x0)
        inst_mem[26] = 32'h00D04D83; // lbu x27, 13(x0)
        inst_mem[27] = 32'h00E01E03; // lh x28, 14(x0)
        inst_mem[28] = 32'h00805E83; // lhu x29, 8(x0)
        inst_mem[29] = 32'h02302423; // sw x3, 40(x0)
        inst_mem[30] = 32'h021004A3; // sb x1, 41(x0)
        inst_mem[31] = 32'h02201723; // sh x2, 46(x0)
        inst_mem[32] = 32'h02802F03; // lw x30, 40(x0)
        inst_mem[33] = 32'h02502823; // sw x5, 48(x0)
        inst_mem[34] = 32'h02602A23; // sw x6, 52(x0)
        inst_mem[35] = 32'h00408463; // beq x1, x4, 8
        inst_mem[36] = 32'h00100F93; // addi x31, x0, 1
        inst_mem[37] = 32'h00209463; // bne x1, x2, 8
        inst_mem[38] = 32'h002F8F93; // addi x31, x31, 2
        inst_mem[39] = 32'h0014C463; // blt x9, x1, 8
        inst_mem[40] = 32'h004F8F93; // addi x31, x31, 4
        inst_mem[41] = 32'h0090D463; // bge x1, x9, 8
        inst_mem[42] = 32'h008F8F93; // addi x31, x31, 8
        inst_mem[43] = 32'h0090E463; // bltu x1, x9, 8
        inst_mem[44] = 32'h010F8F93; // addi x31, x31, 16
        inst_mem[45] = 32'h0014F463; // bgeu x9, x1, 8
        inst_mem[46] = 32'h020F8F93; // addi x31, x31, 32
        inst_mem[47] = 32'h00208463; // beq x1, x2, 8
        inst_mem[48] = 32'h040F8F93; // addi x31, x31, 64
        inst_mem[49] = 32'h008002EF; // jal x5, 8
        inst_mem[50] = 32'h080F8F93; // addi x31, x31, 128
        inst_mem[51] = 32'h00C28367; // jalr x6, 12(x5)
        inst_mem[52] = 32'h100F8F93; // addi x31, x31, 256
        inst_mem[53] = 32'h200F8F93; // addi x31, x31, 512
        inst_mem[54] = 32'h03F02C23; // sw x31, 56(x0)
        inst_mem[55] = 32'h0000006F; // jal x0, 0
    end

    assign inst = inst_mem[inst_addr[11:2]];

endmodule
