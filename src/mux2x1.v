module mux2x1(
    input  wire [31:0] in1, in2,
    input  wire        sel,
    output wire [31:0] y
);

    assign y = (sel == 1'b0) ? in1 : in2;

endmodule
