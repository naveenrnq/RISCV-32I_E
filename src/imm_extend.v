module imm_extend(
    input wire [31:0] inst,
    input wire [2:0] imm_sel,
    output wire [31:0] imm // immediates
    );
    
 
    reg [31:0] imm_r;
 
    // Encoding the Immediates
    always@(*)
        begin
            case(imm_sel)
                // I-TYPE
                3'd0:
                    imm_r = {{20{inst[31]}}, inst[31:20]};

                // S_TYPE
                3'd1:
                    imm_r = {{20{inst[31]}}, inst[31:25], inst[11:7]};

                // B_TYPE
                3'd4:
                    imm_r = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};

                // U_TYPE
                3'd2:
                    imm_r = {inst[31:12], 12'd0};

                // J_TYPE
                3'd3:
                    imm_r = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};

                // R_TYPE
                3'd5:
                    imm_r = {32'd0};

                default: 
                    imm_r = 32'd0;

            endcase
        end
        
        assign imm = imm_r;    
    
endmodule