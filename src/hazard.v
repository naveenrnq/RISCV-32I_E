// Hazard unit
//   Forwarding: MEM (10) or WB (01) result to either ALU input in EX
//   Load-use:   stall IF and ID for one cycle and put a bubble in EX
//   Control:    on a taken branch or jump, flush the two wrong-path instructions
module hazard(
    input  wire        rst,
    input  wire        reg_write_m,
    input  wire        reg_write_w,
    input  wire [4:0]  rd_m,
    input  wire [4:0]  rd_w,
    input  wire [4:0]  rs1_e,
    input  wire [4:0]  rs2_e,
    input  wire [4:0]  rs1_d,
    input  wire [4:0]  rs2_d,
    input  wire [4:0]  rd_e,
    input  wire        load_e,       // instruction in EX is a load
    input  wire [1:0]  pc_src_e,     // nonzero when the instruction in EX redirects the PC
    output wire [1:0]  forward_a,
    output wire [1:0]  forward_b,
    output wire        stall_f,
    output wire        stall_d,
    output wire        flush_d,
    output wire        flush_e
);

    assign forward_a = rst ? 2'b00 :
                       (reg_write_m && (rd_m != 5'd0) && (rd_m == rs1_e)) ? 2'b10 :
                       (reg_write_w && (rd_w != 5'd0) && (rd_w == rs1_e)) ? 2'b01 : 2'b00;

    assign forward_b = rst ? 2'b00 :
                       (reg_write_m && (rd_m != 5'd0) && (rd_m == rs2_e)) ? 2'b10 :
                       (reg_write_w && (rd_w != 5'd0) && (rd_w == rs2_e)) ? 2'b01 : 2'b00;

    wire load_stall = load_e && (rd_e != 5'd0) && ((rd_e == rs1_d) || (rd_e == rs2_d));
    wire redirect   = (pc_src_e != 2'd0);

    assign stall_f = load_stall;
    assign stall_d = load_stall;
    assign flush_d = redirect;
    assign flush_e = load_stall | redirect;

endmodule
