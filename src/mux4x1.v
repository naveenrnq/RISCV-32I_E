module mux4x1(
    input wire [31:0] in1, in2, in3, in4,
    input wire [1:0] sel,
    output wire [31:0] y
);
    
    reg [31:0] y_r;
    
    always @(*) begin
        case(sel)
            2'b00: y_r = in1;
            2'b01: y_r = in2;
            2'b10: y_r = in3;
            2'b11: y_r = in4;
            default: y_r = in1;
        endcase 
    end
        
    assign y = y_r;
    
endmodule