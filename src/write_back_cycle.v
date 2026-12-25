// WB stage: picks the ALU result, load data or PC + 4
module write_back_cycle(
    input  wire [31:0] alu_result_out_w,
    input  wire [31:0] read_data_w,
    input  wire [31:0] pc_plus_out_w,
    input  wire [4:0]  rd_out_w,
    input  wire        reg_write_w,
    input  wire [1:0]  result_src_w,
    output wire [31:0] final_result,
    output wire [4:0]  rd_w,
    output wire        reg_write_out_w
);

    mux3x1 mux_write_back(
        .in1(alu_result_out_w),
        .in2(read_data_w),
        .in3(pc_plus_out_w),
        .sel(result_src_w),
        .y(final_result)
    );

    assign rd_w            = rd_out_w;
    assign reg_write_out_w = reg_write_w;

endmodule
