module pc_increment(
    input [31:0] pc4_in,
    output wire [31:0] pc4_out
    );

    assign pc4_out = pc4_in + 32'd4;
         
endmodule