`timescale 1ns/1ps

// Self-checking testbench for the RV32I pipeline.
// The instruction memory holds a 56-instruction test program that uses all
// 37 implemented RV32I instructions, with back-to-back dependencies
// (forwarding), a load-use stall, taken and not-taken branches, JAL and JALR.
// The program ends in a self loop (jal x0, 0). After it gets there, the
// testbench compares all 32 registers and the first 16 data memory words
// with values from a reference model of the same program.
module riscv_pipeline_tb;

    reg clk;
    reg rst;
    wire [31:0] final_result;

    reg [31:0] expected_reg [0:31];
    reg [31:0] expected_mem [0:15];
    integer i, errors, cycles;

    riscv_pipeline uut (
        .clk(clk),
        .rst(rst),
        .final_result(final_result)
    );

    // 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        expected_reg[0] = 32'h00000000;
        expected_reg[1] = 32'h00000005;
        expected_reg[2] = 32'h0000000A;
        expected_reg[3] = 32'h0000000F;
        expected_reg[4] = 32'h00000005;
        expected_reg[5] = 32'h000000C8;
        expected_reg[6] = 32'h000000D0;
        expected_reg[7] = 32'h0000000F;
        expected_reg[8] = 32'h000000A0;
        expected_reg[9] = 32'hFFFFFFF0;
        expected_reg[10] = 32'hFFFFFFFF;
        expected_reg[11] = 32'h07FFFFFF;
        expected_reg[12] = 32'h00000001;
        expected_reg[13] = 32'h00000000;
        expected_reg[14] = 32'h00000002;
        expected_reg[15] = 32'h00000035;
        expected_reg[16] = 32'hFFFFFFFA;
        expected_reg[17] = 32'h00000028;
        expected_reg[18] = 32'h0000000F;
        expected_reg[19] = 32'hFFFFFFFC;
        expected_reg[20] = 32'h00000001;
        expected_reg[21] = 32'h00000000;
        expected_reg[22] = 32'h12345000;
        expected_reg[23] = 32'h00001058;
        expected_reg[24] = 32'h1234ABCD;
        expected_reg[25] = 32'h1234ABD2;
        expected_reg[26] = 32'hFFFFFFEF;
        expected_reg[27] = 32'h000000BE;
        expected_reg[28] = 32'hFFFFDEAD;
        expected_reg[29] = 32'h0000ABCD;
        expected_reg[30] = 32'h0000050F;
        expected_reg[31] = 32'h00000240;
        expected_mem[0] = 32'h00000001;
        expected_mem[1] = 32'h000000FF;
        expected_mem[2] = 32'h1234ABCD;
        expected_mem[3] = 32'hDEADBEEF;
        expected_mem[4] = 32'h80000000;
        expected_mem[5] = 32'h7FFFFFFF;
        expected_mem[6] = 32'h000000AA;
        expected_mem[7] = 32'h00000F0F;
        expected_mem[8] = 32'hFEDCBA98;
        expected_mem[9] = 32'h00000010;
        expected_mem[10] = 32'h0000050F;
        expected_mem[11] = 32'h000A0000;
        expected_mem[12] = 32'h00000000;
        expected_mem[13] = 32'h0000000F;
        expected_mem[14] = 32'h00000240;
        expected_mem[15] = 32'h00000000;
    end

    initial begin
        $dumpfile("riscv_pipeline.vcd");
        $dumpvars(0, riscv_pipeline_tb);

        rst = 1;
        #12;
        rst = 0;

        // Run until the end-of-program self loop (word 55, byte address 0xDC)
        // has been reached and the pipeline has drained
        cycles = 0;
        while (uut.fetch_unit.pc_out_r != 32'h0000_00DC && cycles < 500) begin
            @(posedge clk);
            cycles = cycles + 1;
        end
        repeat (8) @(posedge clk);

        errors = 0;
        for (i = 0; i < 32; i = i + 1) begin
            if (uut.decode_unit.regf.GPR[i] !== expected_reg[i]) begin
                $display("FAIL x%0d = %h, expected %h", i, uut.decode_unit.regf.GPR[i], expected_reg[i]);
                errors = errors + 1;
            end
        end
        for (i = 0; i < 16; i = i + 1) begin
            if (uut.memory_unit.dmem.data_mem[i] !== expected_mem[i]) begin
                $display("FAIL mem[%0d] = %h, expected %h", i, uut.memory_unit.dmem.data_mem[i], expected_mem[i]);
                errors = errors + 1;
            end
        end

        $display("Program reached its end after %0d cycles", cycles);
        if (errors == 0)
            $display("TEST PASSED: 32 registers and 16 memory words match");
        else
            $display("TEST FAILED: %0d mismatches", errors);
        $finish;
    end

endmodule
