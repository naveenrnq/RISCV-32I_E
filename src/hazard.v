module hazard(
    input  wire  rst,
    input  wire  reg_write_m,
    input  wire  reg_write_w,
    input  wire [4:0]  rd_m,
    input  wire [4:0]  rd_w,
    input  wire [4:0]  rs1_e,
    input  wire [4:0]  rs2_e,
    output wire [1:0]  forward_a,
    output wire [1:0]  forward_b
);

    assign forward_a = (~rst)  ? 2'b00 :
                       (reg_write_m && (rd_m!=5'd0) && (rd_m==rs1_e)) ? 2'b10 :
                       (reg_write_w && (rd_w!=5'd0) && (rd_w==rs1_e)) ? 2'b01 : 2'b00;
                        
    assign forward_b = (~rst)  ? 2'b00 :
                       (reg_write_m && (rd_m!=5'd0) && (rd_m==rs2_e)) ? 2'b10 :
                       (reg_write_w && (rd_w!=5'd0) && (rd_w==rs2_e)) ? 2'b01 : 2'b00;

endmodule