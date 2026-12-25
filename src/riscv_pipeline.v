`timescale 1ns/1ps

// RV32I five-stage pipelined processor, top level
//   IF -> ID -> EX -> MEM -> WB
// with forwarding, load-use stalls and branch/jump flushes (hazard.v)
module riscv_pipeline(
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] final_result
);

    // IF/ID
    wire [31:0] inst_d, pc_d, pc_plus4_d;

    // ID/EX
    wire [31:0] rs1_data_e, rs2_data_e, imm_e, pc_e, pc_plus4_e;
    wire [4:0]  rd_e, rs1_e, rs2_e, rs1_d, rs2_d;
    wire [1:0]  pc_src_e, result_src_e, alu_a_src_e;
    wire        mem_write_e, alu_src_e, branch_e, jump_e, reg_write_e;
    wire [3:0]  alu_control_e;
    wire [2:0]  func3_e;

    // EX outputs and EX/MEM
    wire [1:0]  pc_src_out;
    wire [31:0] pc_target_e, jalr_target_e;
    wire        reg_write_m, mem_write_m;
    wire [1:0]  result_src_m;
    wire [2:0]  func3_m;
    wire [31:0] alu_output_m, write_data_m, pc_plus4_m;
    wire [4:0]  rd_m;

    // MEM/WB
    wire        reg_write_w_r;
    wire [1:0]  result_src_w;
    wire [31:0] read_data_w, alu_result_w, pc_plus4_w;
    wire [4:0]  rd_w_r;

    // WB
    wire        reg_write_w;
    wire [4:0]  rd_w;

    // Hazard unit
    wire [1:0]  forward_a, forward_b;
    wire        stall_f, stall_d, flush_d, flush_e;

    fetch fetch_unit(
        .clk(clk),
        .rst(rst),
        .stall_f(stall_f),
        .stall_d(stall_d),
        .flush_d(flush_d),
        .pc_src(pc_src_out),
        .pc_target(pc_target_e),
        .jalr_target(jalr_target_e),
        .inst_mem_out_1(inst_d),
        .pc_out_1(pc_d),
        .pc_plus_out_1(pc_plus4_d)
    );

    decode decode_unit(
        .clk(clk),
        .rst(rst),
        .flush_e(flush_e),
        .reg_write_en_w(reg_write_w),
        .instruction_d(inst_d),
        .pc_out_d(pc_d),
        .pc_plus_out_d(pc_plus4_d),
        .result_w(final_result),
        .rd_w(rd_w),
        .rs1_data_e(rs1_data_e),
        .rs2_data_e(rs2_data_e),
        .pc_out_e(pc_e),
        .pc_plus_out_e(pc_plus4_e),
        .imm_extend_e(imm_e),
        .rd_e(rd_e),
        .pc_src_e(pc_src_e),
        .write_enable_e(mem_write_e),
        .alu_src_e(alu_src_e),
        .alu_a_src_e(alu_a_src_e),
        .branch_e(branch_e),
        .jump_e(jump_e),
        .reg_write_en_e(reg_write_e),
        .alu_control_e(alu_control_e),
        .func3_data_size_e(func3_e),
        .result_src_e(result_src_e),
        .rs1_e(rs1_e),
        .rs2_e(rs2_e),
        .rs1_d(rs1_d),
        .rs2_d(rs2_d)
    );

    execute execute_unit(
        .clk(clk),
        .rst(rst),
        .reg_write_e(reg_write_e),
        .mem_write_e(mem_write_e),
        .pc_src_e(pc_src_e),
        .branch_e(branch_e),
        .jump_e(jump_e),
        .alu_control_e(alu_control_e),
        .result_src_e(result_src_e),
        .alu_src_e(alu_src_e),
        .alu_a_src_e(alu_a_src_e),
        .func3_e(func3_e),
        .rs1_data_e(rs1_data_e),
        .rs2_data_e(rs2_data_e),
        .pc_out_e(pc_e),
        .imm_data_e(imm_e),
        .pc_plus_out_e(pc_plus4_e),
        .forward_a(forward_a),
        .forward_b(forward_b),
        .rd_e(rd_e),
        .final_result(final_result),
        .alu_result_3(alu_output_m),
        .pc_src_out(pc_src_out),
        .pc_target_e(pc_target_e),
        .jalr_target_e(jalr_target_e),
        .reg_write_m(reg_write_m),
        .mem_write_m(mem_write_m),
        .result_src_m(result_src_m),
        .func3_m(func3_m),
        .alu_output_m(alu_output_m),
        .write_data_m(write_data_m),
        .pc_plus_out_m(pc_plus4_m),
        .rd_m(rd_m)
    );

    memory_cycle memory_unit(
        .clk(clk),
        .rst(rst),
        .reg_write_m(reg_write_m),
        .mem_write_m(mem_write_m),
        .result_src_m(result_src_m),
        .func3_m(func3_m),
        .alu_output_m(alu_output_m),
        .write_data_m(write_data_m),
        .pc_plus_out_m(pc_plus4_m),
        .rd_m(rd_m),
        .reg_write_w(reg_write_w_r),
        .result_src_w(result_src_w),
        .read_data_w(read_data_w),
        .alu_result_out_w(alu_result_w),
        .pc_plus_out_w(pc_plus4_w),
        .rd_out_w(rd_w_r)
    );

    write_back_cycle write_back_cycle_unit(
        .alu_result_out_w(alu_result_w),
        .read_data_w(read_data_w),
        .pc_plus_out_w(pc_plus4_w),
        .rd_out_w(rd_w_r),
        .reg_write_w(reg_write_w_r),
        .result_src_w(result_src_w),
        .final_result(final_result),
        .rd_w(rd_w),
        .reg_write_out_w(reg_write_w)
    );

    hazard hazard_unit(
        .rst(rst),
        .reg_write_m(reg_write_m),
        .reg_write_w(reg_write_w),
        .rd_m(rd_m),
        .rd_w(rd_w),
        .rs1_e(rs1_e),
        .rs2_e(rs2_e),
        .rs1_d(rs1_d),
        .rs2_d(rs2_d),
        .rd_e(rd_e),
        .load_e(result_src_e == 2'd1),
        .pc_src_e(pc_src_out),
        .forward_a(forward_a),
        .forward_b(forward_b),
        .stall_f(stall_f),
        .stall_d(stall_d),
        .flush_d(flush_d),
        .flush_e(flush_e)
    );

endmodule
