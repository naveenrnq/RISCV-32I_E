module execute(
    input wire clk,
    input wire rst,
    input wire reg_write_e,
    input wire mem_write_e,
    input wire pc_src_e,
    input wire branch_e,
    input wire [2:0] alu_control_e,
    input wire [1:0] result_src_e,
    input wire alu_src_e,
    input wire [31:0] rs1_e,
    input wire [31:0] rs2_e,
    input wire [31:0] rs1_data_e,
    input wire [31:0] rs2_data_e,
    input wire [31:0] pc_out_e,
    input wire [31:0] imm_data_e,
    input wire [31:0] pc_plus_out_e,
    input wire [2:0] forward_a,
    input wire [2:0] forward_b,
    input wire [4:0] rd_e,
    input wire [31:0] final_result,
    input wire [31:0] alu_result_3,

    output wire reg_write_m,
    output wire mem_write_m,
    output wire pc_src_out,
    output wire branch_out,
    output wire [1:0] result_src_m,
    output wire [31:0] alu_output_m,
    output wire [31:0] write_data_m,
    output wire [31:0] pc_plus_out_m,
    output wire [31:0] pc_target_m,
    output wire [31:0] rs1_2,
    output wire [31:0] rs2_2,
    output wire [4:0] rd_m
);

    wire [31:0] write_data_r;
    wire [31:0] src_b_e;
    wire [31:0] alu_output_r, forward_a_output;

    mux3x1 mux_alu_src1(
        .in1(rs1_data_e),
        .in2(final_result),
        .in3(alu_result_3),
        .sel(forward_a),
        .y(forward_a_output)
    );

    mux3x1 mux_write_data(
        .in1(rs2_data_e),
        .in2(final_result),
        .in3(alu_result_3),
        .sel(forward_b),
        .y(write_data_r)
    );

    mux2x1 mux_alu_src2(
        .in1(write_data_r),
        .in2(imm_data_e),
        .sel(alu_src_e),
        .y(src_b_e)
    );

    alu alu_unit(
        .in1(forward_a_output),
        .in2(src_b_e),
        .alu_control(alu_control_e),
        .alu_output(alu_output_r),
        .branch(pc_src_e)
    );

    d_ff dff_reg_write(
        .d(reg_write_e),
        .clk(clk),
        .rst(rst),
        .y(reg_write_m)
    );

    d_ff dff_result_src(
        .d(result_src_e),
        .clk(clk),
        .rst(rst),
        .y(result_src_m)
    );

    d_ff dff_mem_write(
        .d(mem_write_e),
        .clk(clk),
        .rst(rst),
        .y(mem_write_m)
    );

    d_ff dff_alu_output(
        .d(alu_output_r),
        .clk(clk),
        .rst(rst),
        .y(alu_output_m)
    );

    d_ff dff_write_data(
        .d(rs2_data_e),
        .clk(clk),
        .rst(rst),
        .y(write_data_m)
    );

    d_ff dff_pc_plus_out(
        .d(pc_plus_out_e),
        .clk(clk),
        .rst(rst),
        .y(pc_plus_out_m)
    );

    d_ff rde(
        .d(rd_e),
        .clk(clk),
        .rst(rst),
        .y(rd_m)
    );

    assign pc_target_m = pc_out_e + imm_data_e;
    assign rs1_e = rs1_2;
    assign rs2_e = rs2_2;
    assign branch_e = branch_out;

endmodule