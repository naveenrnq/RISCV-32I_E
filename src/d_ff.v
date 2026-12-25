// Pipeline register: WIDTH bits, async reset, enable (for stalls) and
// synchronous clear (for flushes)
module d_ff #(
    parameter WIDTH = 1
)(
    input  wire [WIDTH-1:0] d,
    input  wire             clk,
    input  wire             rst,
    input  wire             en,
    input  wire             clr,
    output wire [WIDTH-1:0] y
);
    reg [WIDTH-1:0] q;

    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= {WIDTH{1'b0}};
        else if (clr)
            q <= {WIDTH{1'b0}};
        else if (en)
            q <= d;
    end

    assign y = q;

endmodule
