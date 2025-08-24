module alu(
    input  wire [31:0] in1, 
    input  wire [31:0] in2,
    input  wire [3:0] alu_control,
    output wire [31:0] alu_output,
    output wire  branch 
);

    reg [31:0] alu_output_r;
    reg branch_r;

    always@(*) begin
        alu_output_r = 32'b0;
        branch_r    = 1'b0;

        case(alu_control)
            4'b0000: alu_output_r = in1 + in2; // ADD
            4'b0001: alu_output_r = in1 - in2; // SUB
            4'b0010: alu_output_r = in1 & in2; // AND
            4'b0011: alu_output_r = in1 | in2; // OR
            4'b0100: alu_output_r = in1 ^ in2; // XOR
            4'b0101: alu_output_r = in1 << in2[4:0]; // SLL
            4'b0110: alu_output_r = in1 >> in2[4:0]; // SRL
            4'b0111: alu_output_r = $signed(in1) >>> in2[4:0]; // SRA
            4'b1000: alu_output_r = ($signed(in1) < $signed(in2)) ? 32'b1 : 32'b0; // SLT
            4'b1001: alu_output_r = (in1 < in2) ? 32'b1 : 32'b0; // SLTU
            4'b1010: branch_r    = (in1 == in2) ? 1'b1 : 1'b0; // BEQ
            4'b1011: branch_r    = ($signed(in1) != $signed(in2)) ? 1'b1 : 1'b0; // BNE
            4'b1100: branch_r    = ($signed(in1) < $signed(in2)) ? 1'b1 : 1'b0; // BLT
            4'b1101: branch_r    = ($signed(in1) >= $signed(in2)) ? 1'b1 : 1'b0; // BGE
            4'b1110: branch_r    = (in1 < in2) ? 1'b1 : 1'b0; // BLTU
            4'b1111: branch_r    = (in1 >= in2) ? 1'b1 : 1'b0; // BGEU
            default: alu_output_r = 32'b0;
        endcase
    end
    
    assign branch = branch_r;
    assign alu_output = alu_output_r;    

endmodule