// ID stage: control unit, register file, immediate generator and the ID/EX register
module decode(
    input  wire        clk,
    input  wire        rst,
    input  wire        flush_e,         // turn the instruction entering EX into a bubble
    input  wire        reg_write_en_w,
    input  wire [31:0] instruction_d,
    input  wire [31:0] pc_out_d,
    input  wire [31:0] pc_plus_out_d,
    input  wire [31:0] result_w,
    input  wire [4:0]  rd_w,
    output wire [31:0] rs1_data_e,
    output wire [31:0] rs2_data_e,
    output wire [31:0] pc_out_e,
    output wire [31:0] pc_plus_out_e,
    output wire [31:0] imm_extend_e,
    output wire [4:0]  rd_e,
    output wire [1:0]  pc_src_e,
    output wire        write_enable_e,
    output wire        alu_src_e,
    output wire [1:0]  alu_a_src_e,
    output wire        branch_e,
    output wire        jump_e,
    output wire        reg_write_en_e,
    output wire [3:0]  alu_control_e,
    output wire [2:0]  func3_data_size_e,
    output wire [1:0]  result_src_e,
    output wire [4:0]  rs1_e,
    output wire [4:0]  rs2_e,
    output wire [4:0]  rs1_d,           // to the hazard unit
    output wire [4:0]  rs2_d
);

    wire [31:0] imm_out_r;
    wire [31:0] rs1_data_r, rs2_data_r;
    wire [1:0]  pc_src_r, result_src_r, alu_a_src_r;
    wire        write_enable_r, alu_src_r;
    wire [3:0]  alu_control_r;
    wire [2:0]  func3_data_size_r, imm_src_r;
    wire        reg_write_en_r, jump_r, branch_r;

    wire [4:0] rd_d = instruction_d[11:7];
    assign rs1_d = instruction_d[19:15];
    assign rs2_d = instruction_d[24:20];

    imm_extend imm_ext(
        .inst(instruction_d),
        .imm_sel(imm_src_r),
        .imm(imm_out_r)
    );

    reg_file regf(
        .clk(clk),
        .rst(rst),
        .we(reg_write_en_w),
        .read_addr1(rs1_d),
        .read_addr2(rs2_d),
        .write_addr(rd_w),
        .write_data(result_w),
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
        .alu_src(alu_src_r),
        .alu_a_src(alu_a_src_r)
    );

    // ID/EX pipeline register
    d_ff #(32) imm_ff         (.d(imm_out_r),         .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(imm_extend_e));
    d_ff #(32) reg1_ff        (.d(rs1_data_r),        .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(rs1_data_e));
    d_ff #(32) reg2_ff        (.d(rs2_data_r),        .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(rs2_data_e));
    d_ff #(2)  pc_src_ff      (.d(pc_src_r),          .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(pc_src_e));
    d_ff #(2)  result_src_ff  (.d(result_src_r),      .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(result_src_e));
    d_ff #(1)  write_enable_ff(.d(write_enable_r),    .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(write_enable_e));
    d_ff #(4)  alu_control_ff (.d(alu_control_r),     .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(alu_control_e));
    d_ff #(1)  alu_src_ff     (.d(alu_src_r),         .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(alu_src_e));
    d_ff #(2)  alu_a_src_ff   (.d(alu_a_src_r),       .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(alu_a_src_e));
    d_ff #(3)  func3_ff       (.d(func3_data_size_r), .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(func3_data_size_e));
    d_ff #(1)  reg_write_en_ff(.d(reg_write_en_r),    .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(reg_write_en_e));
    d_ff #(1)  jump_ff        (.d(jump_r),            .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(jump_e));
    d_ff #(1)  branch_ff      (.d(branch_r),          .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(branch_e));
    d_ff #(32) pc_out_ff      (.d(pc_out_d),          .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(pc_out_e));
    d_ff #(32) pc_plus_ff     (.d(pc_plus_out_d),     .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(pc_plus_out_e));
    d_ff #(5)  rd_d_ff        (.d(rd_d),              .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(rd_e));
    d_ff #(5)  rs1_ff         (.d(rs1_d),             .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(rs1_e));
    d_ff #(5)  rs2_ff         (.d(rs2_d),             .clk(clk), .rst(rst), .en(1'b1), .clr(flush_e), .y(rs2_e));

endmodule
