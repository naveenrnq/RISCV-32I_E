// MEM stage: data memory access and the MEM/WB register
module memory_cycle(
    input  wire        clk,
    input  wire        rst,
    input  wire        reg_write_m,
    input  wire        mem_write_m,
    input  wire [1:0]  result_src_m,
    input  wire [2:0]  func3_m,
    input  wire [31:0] alu_output_m,
    input  wire [31:0] write_data_m,
    input  wire [31:0] pc_plus_out_m,
    input  wire [4:0]  rd_m,
    output wire        reg_write_w,
    output wire [1:0]  result_src_w,
    output wire [31:0] read_data_w,
    output wire [31:0] alu_result_out_w,
    output wire [31:0] pc_plus_out_w,
    output wire [4:0]  rd_out_w
);

    wire [31:0] read_data_m;

    data_memory dmem(
        .clock(clk),
        .func3(func3_m),
        .memoryWriteEnable(mem_write_m),
        .memoryAddress(alu_output_m),
        .writeData(write_data_m),
        .readData(read_data_m)
    );

    // MEM/WB pipeline register
    d_ff #(1)  reg_write_ff (.d(reg_write_m),   .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(reg_write_w));
    d_ff #(2)  result_src_ff(.d(result_src_m),  .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(result_src_w));
    d_ff #(32) read_data_ff (.d(read_data_m),   .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(read_data_w));
    d_ff #(32) alu_result_ff(.d(alu_output_m),  .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(alu_result_out_w));
    d_ff #(32) pc_plus_ff   (.d(pc_plus_out_m), .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(pc_plus_out_w));
    d_ff #(5)  rd_ff        (.d(rd_m),          .clk(clk), .rst(rst), .en(1'b1), .clr(1'b0), .y(rd_out_w));

endmodule
