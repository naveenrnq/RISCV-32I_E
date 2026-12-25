// IF stage: PC, next-PC select, instruction memory and the IF/ID register
module fetch(
    input  wire        clk,
    input  wire        rst,
    input  wire        stall_f,      // hold the PC (load-use stall)
    input  wire        stall_d,      // hold IF/ID (load-use stall)
    input  wire        flush_d,      // clear IF/ID (taken branch or jump)
    input  wire [1:0]  pc_src,       // 0: PC + 4, 1: branch/JAL target, 2: JALR target
    input  wire [31:0] pc_target,
    input  wire [31:0] jalr_target,
    output wire [31:0] inst_mem_out_1,
    output wire [31:0] pc_out_1,
    output wire [31:0] pc_plus_out_1
);

    wire [31:0] pc_next, pc_plus4_r, inst_mem_out_r;
    wire [31:0] pc_out_r;

    mux4x1 pcback(
        .in1(pc_plus4_r),
        .in2(pc_target),
        .in3(jalr_target),
        .in4(32'd0),
        .sel(pc_src),
        .y(pc_next)
    );

    program_counter pc(.pc_in(pc_next), .clk(clk), .reset(rst), .en(~stall_f), .pc_out(pc_out_r));
    inst_memory imem(.inst_addr(pc_out_r), .inst(inst_mem_out_r));
    pc_increment pc_inc(.pc4_in(pc_out_r), .pc4_out(pc_plus4_r));

    // IF/ID pipeline register
    d_ff #(32) pc_ff     (.d(pc_out_r),       .clk(clk), .rst(rst), .en(~stall_d), .clr(flush_d), .y(pc_out_1));
    d_ff #(32) inst_ff   (.d(inst_mem_out_r), .clk(clk), .rst(rst), .en(~stall_d), .clr(flush_d), .y(inst_mem_out_1));
    d_ff #(32) pc_plus_ff(.d(pc_plus4_r),     .clk(clk), .rst(rst), .en(~stall_d), .clr(flush_d), .y(pc_plus_out_1));

endmodule
