// EX stage: forwarding muxes, ALU, branch decision, target addresses and
// the EX/MEM register
module execute(
    input  wire        clk,
    input  wire        rst,
    input  wire        reg_write_e,
    input  wire        mem_write_e,
    input  wire [1:0]  pc_src_e,
    input  wire        branch_e,
    input  wire        jump_e,
    input  wire [3:0]  alu_control_e,
    input  wire [1:0]  result_src_e,
    input  wire        alu_src_e,
    input  wire [1:0]  alu_a_src_e,
    input  wire [2:0]  func3_e,
    input  wire [31:0] rs1_data_e,
    input  wire [31:0] rs2_data_e,
    input  wire [31:0] pc_out_e,
    input  wire [31:0] imm_data_e,
    input  wire [31:0] pc_plus_out_e,
    input  wire [1:0]  forward_a,       // 00: register file, 01: WB, 10: MEM
    input  wire [1:0]  forward_b,
    input  wire [4:0]  rd_e,
    input  wire [31:0] final_result,    // result in WB
    input  wire [31:0] alu_result_3,    // ALU result in MEM

    output wire [1:0]  pc_src_out,      // to fetch: 0 unless a branch is taken or a jump
    output wire [31:0] pc_target_e,     // PC + imm (branches, JAL)
    output wire [31:0] jalr_target_e,   // (rs1 + imm) & ~1
    output wire        reg_write_m,
    output wire        mem_write_m,
    output wire [1:0]  result_src_m,
    output wire [2:0]  func3_m,
    output wire [31:0] alu_output_m,
    output wire [31:0] write_data_m,
    output wire [31:0] pc_plus_out_m,
    output wire [4:0]  rd_m
);

    wire [31:0] write_data_r;
    wire [31:0] src_a_e, src_b_e;
    wire [31:0] alu_output_r, forward_a_output;
    wire        alu_branch;

    mux3x1 mux_forward_a(
        .in1(rs1_data_e),
        .in2(final_result),
        .in3(alu_result_3),
        .sel(forward_a),
        .y(forward_a_output)
    );

    mux3x1 mux_forward_b(
        .in1(rs2_data_e),
        .in2(final_result),
        .in3(alu_result_3),
        .sel(forward_b),
        .y(write_data_r)
    );

    mux3x1 mux_alu_src1(                // rs1, PC (AUIPC) or zero (LUI)
        .in1(forward_a_output),
        .in2(pc_out_e),
        .in3(32'd0),
        .sel(alu_a_src_e),
        .y(src_a_e)
    );

    mux2x1 mux_alu_src2(                // rs2 or immediate
        .in1(write_data_r),
        .in2(imm_data_e),
        .sel(alu_src_e),
        .y(src_b_e)
    );

    alu alu_unit(
        .in1(src_a_e),
        .in2(src_b_e),
        .alu_control(alu_control_e),
        .alu_output(alu_output_r),
        .branch(alu_branch)
    );

    wire take = jump_e | (branch_e & alu_branch);

    assign pc_src_out    = take ? pc_src_e : 2'd0;
    assign pc_target_e   = pc_out_e + imm_data_e;
    assign jalr_target_e = {alu_output_r[31:1], 1'b0};

    // EX/MEM pipeline register
    d_ff #(1)  dff_reg_write  (.d(reg_write_e),   .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(reg_write_m));
    d_ff #(2)  dff_result_src (.d(result_src_e),  .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(result_src_m));
    d_ff #(1)  dff_mem_write  (.d(mem_write_e),   .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(mem_write_m));
    d_ff #(3)  dff_func3      (.d(func3_e),       .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(func3_m));
    d_ff #(32) dff_alu_output (.d(alu_output_r),  .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(alu_output_m));
    d_ff #(32) dff_write_data (.d(write_data_r),  .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(write_data_m));
    d_ff #(32) dff_pc_plus_out(.d(pc_plus_out_e), .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(pc_plus_out_m));
    d_ff #(5)  rde            (.d(rd_e),          .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(rd_m));

endmodule
