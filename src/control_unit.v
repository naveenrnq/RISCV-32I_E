module control_unit(
    input wire [31:0] inst,   
    output wire [1:0] pc_src,
    output wire [1:0] result_src,
    output wire write_enable,
    output wire [3:0] alu_control,
    output wire [2:0] imm_src,
    output wire reg_write_enable,
    output wire [2:0] func3_data_size,  
    output wire jump,
    output wire branch,
    output wire alu_src
);
    reg [1:0] pc_src_r;
    reg [1:0] result_src_r;    
    reg write_enable_r;
    reg [3:0] alu_control_r;
    reg [2:0] imm_src_r;
    reg reg_write_enable_r;
    reg [2:0] func3_data_size_r;
    reg jump_r, branch_r;
    reg alu_src_r;
    
    wire [6:0] opcode = inst[6:0];
    wire [2:0] funct3 = inst[14:12];
    wire [6:0] funct7 = inst[31:25];
    
    always@(*)
        begin
            pc_src_r = 2'd0;
            result_src_r = 2'd0;    
            write_enable_r = 0;
            alu_control_r = 4'd0;
            imm_src_r = 3'b000;
            reg_write_enable_r = 0;
            func3_data_size_r = 0;
            jump_r = 0;
            branch_r = 0;
            alu_src_r = 1'b0;

            case(opcode)
    
                `RTYPE: begin
                    pc_src_r = 2'd0;
                    result_src_r = 2'd0;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    func3_data_size_r = 3'b000;
                    jump_r = 0;
                    branch_r = 0;
                    imm_src_r = 3'b101;
                    alu_src_r = 1'b0;
                    
                        case(funct3)
                            3'b000: alu_control_r = (funct7 == 7'b0100000) ? 4'b0001 : 4'b0000; // SUB/ADD
                            3'b100: alu_control_r = 4'b0100; // XOR
                            3'b110: alu_control_r = 4'b0011; // OR
                            3'b111: alu_control_r = 4'b0010; // AND 
                            3'b001: alu_control_r = 4'b0101; // SLL
                            3'b101: alu_control_r = (funct7 == 7'b0100000) ? 4'b0111 : 4'b0110; // SRA/SRL
                            3'b010: alu_control_r = 4'b1000; // SLT
                            3'b011: alu_control_r = 4'b1001; // SLTU
                            default: alu_control_r = 4'b0000;
                        endcase
                    end
                    
                `ITYPE: begin
                    pc_src_r = 2'd0;
                    result_src_r = 2'd0;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    func3_data_size_r = 3'b000;
                    jump_r = 0;
                    branch_r = 0;
                    imm_src_r = 3'b000;
                    alu_src_r = 1'b1;
                    
                        case(funct3)
                        3'b000: alu_control_r = 4'b0000; // ADDI                            

                        3'b100: alu_control_r = 4'b0100; // XORI
                        3'b110: alu_control_r = 4'b0011; // ORI
                        3'b111: alu_control_r = 4'b0010; // ANDI
                        3'b001: alu_control_r = 4'b0101; // SLLI
                        3'b101: alu_control_r = (funct7 == 7'b0100000) ? 4'b0111 : 4'b0110; // SRAI/SRLI
                        3'b010: alu_control_r = 4'b1000; // SLTI
                        3'b011: alu_control_r = 4'b1001; // SLTIU
                        default: alu_control_r = 4'b0000;
                    endcase
                end                    

                `ITYPELOAD: begin
                    pc_src_r = 2'd0;
                    result_src_r = 2'd1;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    jump_r = 0;
                    branch_r = 0;
                    imm_src_r = 3'b000;
                    alu_src_r = 1'b1;
                    alu_control_r = 4'b0000; // ADD - LOAD/STORE
                    
                    case(funct3)
                        3'b000: func3_data_size_r = 3'b000; // lb                           
                        3'b001: func3_data_size_r = 3'b001; // lh                        
                        3'b100: func3_data_size_r = 3'b100; // lbu
                        3'b101: func3_data_size_r = 3'b101; // lhu
                        default: func3_data_size_r = 3'b010;
                    endcase
                    
                end

                `STYPE: begin
                    pc_src_r = 2'd0;
                    write_enable_r = 1;                    
                    reg_write_enable_r = 0;
                    jump_r = 0;
                    branch_r = 0;
                    imm_src_r = 3'b001;
                    alu_src_r = 1'b1;
                    alu_control_r = 4'b0000; // ADD - LOAD/STORE
                    
                    case(funct3)
                        3'b000: func3_data_size_r = 3'b000; // sb                           
                        3'b001: func3_data_size_r = 3'b001; // sh 
                        default: func3_data_size_r = 3'b010;
                    endcase
                    
                end
   
                `BTYPE: begin
                    pc_src_r = 2'd1;
                    result_src_r = 2'd0;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 0;
                    jump_r = 1;
                    imm_src_r = 3'd4;
                    alu_src_r = 1'b1;                    
                    
                    case (funct3)
                      3'b000: begin  // BEQ
                        alu_control_r = 4'b1010;
                        branch_r      = 1'b1;
                      end
                      3'b001: begin  // BNE
                        alu_control_r = 4'b1011;
                        branch_r      = 1'b0;
                      end
                      3'b100: begin  // BLT
                        alu_control_r = 4'b1100;
                        branch_r      = 1'b0;
                      end
                      3'b101: begin  // BGE
                        alu_control_r = 4'b1101;
                        branch_r      = 1'b0;
                      end
                      3'b110: begin  // BLTU
                        alu_control_r = 4'b1110;
                        branch_r      = 1'b0;
                      end
                      3'b111: begin  // BGEU
                        alu_control_r = 4'b1111;
                        branch_r      = 1'b0;
                      end
                      default: begin
                        alu_control_r = 4'b1010;
                        branch_r      = 1'b0;
                      end
                    endcase
                end
    
                `JTYPE: begin
                    pc_src_r = 2'd1;
                    result_src_r = 2'd2;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    jump_r = 1;
                    imm_src_r = 3'd3;
                    alu_src_r = 1'b1;
                    alu_control_r = 4'b0000; // ADD - JAL
                    branch_r = 0;
                end
     
                `ITYPEJALR: begin
                    pc_src_r = 2'd2;
                    result_src_r = 2'd2;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    jump_r = 1;
                    branch_r = 0;
                    imm_src_r = 3'd0;
                    alu_src_r = 1'b1;
                    alu_control_r = 4'b0000; // ADD - LOAD/STORE
                end
    
                `UTYPE: begin
                    pc_src_r = 2'd0;
                    result_src_r = 2'd3;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    jump_r = 0;
                    branch_r = 0;
                    imm_src_r = 3'd2;
                    alu_src_r = 1'b1;
                    alu_control_r = 4'b0000; // ADD - LOAD/STORE
                end
    
                `UTYPEAUIPC: begin
                    pc_src_r = 2'd0;
                    result_src_r = 2'd2;    
                    write_enable_r = 0;                    
                    reg_write_enable_r = 1;
                    jump_r = 0;
                    branch_r = 0;
                    imm_src_r = 3'd2;
                    alu_src_r = 1'b1;
                    alu_control_r = 4'b0000; // ADD - LOAD/STORE
                end
    
            endcase
        
    end  
   
    assign alu_control = alu_control_r;
    assign pc_src = pc_src_r;
    assign result_src = result_src_r;    
    assign write_enable = write_enable_r;                    
    assign reg_write_enable = reg_write_enable_r;
    assign func3_data_size = func3_data_size_r;
    assign jump = jump_r;
    assign branch = branch_r;
    assign imm_src = imm_src_r;
    assign alu_src = alu_src_r;
    

endmodule