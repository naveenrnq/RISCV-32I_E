module program_counter(
    input wire [31:0] pc_in,
    input wire clk,
    input wire reset,
    output wire [31:0] pc_out
);
    reg [31:0] PC;
    reg [31:0] count;
    always @(posedge clk or posedge reset) begin
        if (reset) begin            
            PC <= 32'b0;
            count <= 32'b0;            
        end else begin
            if (count < 1'b1) 
                count <= count + 1;           
            else 
                PC <= pc_in;
        end
    end
    
    assign pc_out = PC;    
endmodule