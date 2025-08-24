module mux2x1(
    input [31:0] in1, in2,
    input sel,
    output [31:0] y
);

    assign y = (sel == 0) ? in1 : in2;

endmodule