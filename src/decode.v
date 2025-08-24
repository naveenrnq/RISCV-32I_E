module decode(
    input wire clk,
    input wire rst,
    input wire reg_write_en_w,
    input wire [31:0] instruction_d,
    input wire [31:0] pc_out_d,
    input wire [31:0] pc_plus_out_d,
    input wire [31:0] result_w,
    input wire [4:0] rd_w,
    output wire [31:0] rs1_data_e,
    output wire [31:0] rs2_data_e,
    output wire [31:0] pc_out_e,
    output wire [31:0] pc_plus_out_e,
    output wire [31:0] imm_extend_d,
    output wire [4:0] rd_e,
    output wire pc_src_e,
    output wire write_enable_e,
    output wire alu_src_e,
    output wire branch_e,
    output wire jump_e,
    output wire reg_write_en_e,
    output wire [3:0] alu_control_e,
    output wire [2:0] func3_data_size_e,
    output wire [1:0] result_src_e,
    output wire [4:0] rs1_e,
    output wire [4:0] rs2_e
);

    wire imm_src;
    wire [31:0] imm_out_r;
    wire [31:0] rs1_data_r, rs2_data_r;
    wire [1:0] pc_src_r, result_src_r;
    wire write_enable_r, alu_src_r;
    wire [3:0] alu_control_r;
    wire [2:0] func3_data_size_r, imm_src_r;
    wire reg_write_en_r, jump_r, branch_r;

    wire [31:0] pc_out_r, pc_plus_out_r;

    wire [31:0] rs1_data_d, rs2_data_d;

    wire [4:0] rd_d = rd_w[11:7];
    wire [4:0] rs1d = instruction_d[19:15];
    wire [4:0] rs2d = instruction_d[24:20];

    imm_extend imm_ext(
        .inst(instruction_d),
        .imm_sel(imm_src),
        .imm(imm_out_r)
    );

    reg_file regf(
        .clk(clk),
        .rst(rst),
        .we(reg_write_w),
        .write_data(result_w),
        .inst(instruction_d),
        .read_data1(rs1_data_r),
        .read_data2(rs2_data_r)
    );

    control_unit ctrl_unit(
        .inst(instruction_d),
        .pc_src(pc_src_r),
        .result_src(result_src_r),
        .write_enable(write_enable_r),
        .alu_control(alu_control_r),
        .imm_src(imm_src_r),
        .reg_write_enable(reg_write_en_r),
        .func3_data_size(func3_data_size_r),
        .jump(jump_r),
        .branch(branch_r),
        .alu_src(alu_src_r)
    );

    d_ff imm_ff(.d(imm_out_r), .clk(clk), .rst(rst), .y(imm_extend_d));
    d_ff reg1_ff(.d(rs1_data_r), .clk(clk), .rst(rst), .y(rs1_data_e));
    d_ff reg2_ff(.d(rs2_data_r), .clk(clk), .rst(rst), .y(rs2_data_e));
    d_ff pc_src_ff(.d(pc_src_r), .clk(clk), .rst(rst), .y(pc_src_e));
    d_ff result_src_ff(.d(result_src_r), .clk(clk), .rst(rst), .y(result_src_e));
    d_ff write_enable_ff(.d(write_enable_r), .clk(clk), .rst(rst), .y(write_enable_e));
    d_ff alu_control_ff(.d(alu_control_r), .clk(clk), .rst(rst), .y(alu_control_e));
    d_ff imm_src_ff(.d(imm_src_r), .clk(clk), .rst(rst), .y(alu_src_e));
    d_ff reg_write_en_ff(.d(reg_write_en_r), .clk(clk), .rst(rst), .y(reg_write_en_e));
    d_ff jump_ff(.d(jump_r), .clk(clk), .rst(rst), .y(jump_e));
    d_ff branch_ff(.d(branch_r), .clk(clk), .rst(rst), .y(branch_e));
    d_ff pc_out_ff(.d(pc_out_d), .clk(clk), .rst(rst), .y(pc_out_e));
    d_ff pc_plus_ff(.d(pc_plus_d), .clk(clk), .rst(rst), .y(pc_plus_out_e));
    d_ff rd_d_ff(.d(rd_d), .clk(clk), .rst(rst), .y(rd_e));
    d_ff rs1_ff(.d(rs1d), .clk(clk), .rst(rst), .y(rs1_e));
    d_ff rs2_ff(.d(rs2d), .clk(clk), .rst(rst), .y(rs2_e));

endmodule