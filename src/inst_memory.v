module inst_memory (
  input wire clk,
  input wire rst,
  input wire [31:0] inst_addr,
  output wire [31:0] inst 
);
    
    reg [31:0] inst_mem [0:1023];
    reg [31:0] inst_r;
  
    initial begin
        inst_mem[0] = 32'b 0000000_00110_00101_000_0100_0_1100011 ; // BEQ
        inst_mem[4] = 32'b 1111111_00110_00101_001_1110_1_1100011 ; // BNE
        inst_mem[8] = 32'b 0000000_00010_00001_100_0110_0_1100011 ; // BLT
        inst_mem[12] = 32'b 0000000_00100_00011_101_1010_0_1100011 ; // BGE
        inst_mem[32] = 32'b 0000000_01000_00111_110_1100_0_1100011 ; // BLTU
        inst_mem[28] = 32'b 1111111_01010_01001_111_1000_1_1100011 ; // BGEU
    end 

    always @(posedge clk or posedge rst) begin
        if(rst == 1'b1) begin
            inst_r <= 32'b0;
        end else begin
            inst_r <= inst_mem[inst_addr];
        end
    end
    
    assign inst = inst_r;
  
endmodule