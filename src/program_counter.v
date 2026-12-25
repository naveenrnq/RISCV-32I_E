module program_counter(
    input  wire [31:0] pc_in,
    input  wire        clk,
    input  wire        reset,
    input  wire        en,      // low while the pipeline is stalled
    output wire [31:0] pc_out
);
    reg [31:0] PC;

    always @(posedge clk or posedge reset) begin
        if (reset)
            PC <= 32'b0;
        else if (en)
            PC <= pc_in;
    end

    assign pc_out = PC;
endmodule
