module d_ff(
    input wire d,
    input wire clk,
    input wire rst,
    output wire y
);
    reg q;
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 1'b0;
        else
            q <= d;
    end

    assign y = q;

endmodule