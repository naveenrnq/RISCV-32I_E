module fetch(
    input wire pc_src, clk, rst,
    input wire [31:0] pc_target,
    output wire [31:0] inst_mem_out_1, pc_out_1, pc_plus_out_1
);

    wire [31:0] pc_next, pc_plus4_r, inst_mem_out_r, alu_result;
    wire [31:0] pc_out_r;

    mux4x1 pcback(.in1(pc_plus4_r), .in2(pc_target), .in3({alu_result, 1'b0}), .in4(32'd0), .sel(pc_src), .y(pc_next));
    program_counter pc(.pc_in(pc_next), .clk(clk), .reset(rst), .pc_out(pc_out_r));
    inst_memory imem(.clk(clk), .rst(rst), .inst_addr(pc_out_r), .inst(inst_mem_out_r));
    pc_increment pc_inc(.pc4_in(pc_out_r), .pc4_out(pc_plus4_r));

    d_ff pc_ff(.d(pc_out_r), .clk(clk), .rst(rst), .y(pc_out_1));
    d_ff inst_ff(.d(inst_mem_out_r), .clk(clk), .rst(rst), .y(inst_mem_out_1));
    d_ff pc_plus_ff(.d(pc_plus4_r), .clk(clk), .rst(rst), .y(pc_plus_out_1));

endmodule