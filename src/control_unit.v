`include "riscv_defines.vh"

// Main decoder. Turns opcode, funct3 and funct7 into the control signals
// that travel down the pipeline with the instruction.
//   pc_src      0: PC + 4   1: PC + imm (branch, JAL)   2: rs1 + imm (JALR)
//   result_src  0: ALU      1: data memory              2: PC + 4
//   alu_a_src   0: rs1      1: PC (AUIPC)               2: zero (LUI)
//   alu_src     0: rs2      1: immediate
module control_unit(
    input  wire [31:0] inst,
    output wire [1:0]  pc_src,
    output wire [1:0]  result_src,
    output wire        write_enable,
    output wire [3:0]  alu_control,
    output wire [2:0]  imm_src,
    output wire        reg_write_enable,
    output wire [2:0]  func3_data_size,
    output wire        jump,
    output wire        branch,
    output wire        alu_src,
    output wire [1:0]  alu_a_src
);
    reg [1:0] pc_src_r;
    reg [1:0] result_src_r;
    reg       write_enable_r;
    reg [3:0] alu_control_r;
    reg [2:0] imm_src_r;
    reg       reg_write_enable_r;
    reg       jump_r, branch_r;
    reg       alu_src_r;
    reg [1:0] alu_a_src_r;

    wire [6:0] opcode = inst[6:0];
    wire [2:0] funct3 = inst[14:12];
    wire [6:0] funct7 = inst[31:25];

    always @(*) begin
        pc_src_r           = 2'd0;
        result_src_r       = 2'd0;
        write_enable_r     = 1'b0;
        alu_control_r      = `ADD;
        imm_src_r          = 3'd0;
        reg_write_enable_r = 1'b0;
        jump_r             = 1'b0;
        branch_r           = 1'b0;
        alu_src_r          = 1'b0;
        alu_a_src_r        = 2'd0;

        case (opcode)

            `RTYPE: begin
                reg_write_enable_r = 1'b1;
                imm_src_r          = 3'd5;
                case (funct3)
                    3'b000:  alu_control_r = (funct7 == 7'b0100000) ? `SUB : `ADD;
                    3'b100:  alu_control_r = `XOR;
                    3'b110:  alu_control_r = `OR;
                    3'b111:  alu_control_r = `AND;
                    3'b001:  alu_control_r = `SLL;
                    3'b101:  alu_control_r = (funct7 == 7'b0100000) ? `SRA : `SRL;
                    3'b010:  alu_control_r = `SLT;
                    3'b011:  alu_control_r = `SLTU;
                    default: alu_control_r = `ADD;
                endcase
            end

            `ITYPE: begin
                reg_write_enable_r = 1'b1;
                imm_src_r          = 3'd0;
                alu_src_r          = 1'b1;
                case (funct3)
                    3'b000:  alu_control_r = `ADD;   // ADDI
                    3'b100:  alu_control_r = `XOR;   // XORI
                    3'b110:  alu_control_r = `OR;    // ORI
                    3'b111:  alu_control_r = `AND;   // ANDI
                    3'b001:  alu_control_r = `SLL;   // SLLI
                    3'b101:  alu_control_r = (funct7 == 7'b0100000) ? `SRA : `SRL; // SRAI/SRLI
                    3'b010:  alu_control_r = `SLT;   // SLTI
                    3'b011:  alu_control_r = `SLTU;  // SLTIU
                    default: alu_control_r = `ADD;
                endcase
            end

            `ITYPELOAD: begin                       // LB LH LW LBU LHU
                reg_write_enable_r = 1'b1;
                result_src_r       = 2'd1;
                imm_src_r          = 3'd0;
                alu_src_r          = 1'b1;
                alu_control_r      = `ADD;
            end

            `STYPE: begin                           // SB SH SW
                write_enable_r = 1'b1;
                imm_src_r      = 3'd1;
                alu_src_r      = 1'b1;
                alu_control_r  = `ADD;
            end

            `BTYPE: begin                           // compare rs1 with rs2
                pc_src_r  = 2'd1;
                branch_r  = 1'b1;
                imm_src_r = 3'd4;
                alu_src_r = 1'b0;
                case (funct3)
                    3'b000:  alu_control_r = `BEQ;
                    3'b001:  alu_control_r = `BNE;
                    3'b100:  alu_control_r = `BLT;
                    3'b101:  alu_control_r = `BGE;
                    3'b110:  alu_control_r = `BLTU;
                    3'b111:  alu_control_r = `BGEU;
                    default: begin
                        alu_control_r = `BEQ;
                        branch_r      = 1'b0;
                    end
                endcase
            end

            `JTYPE: begin                           // JAL
                pc_src_r           = 2'd1;
                result_src_r       = 2'd2;
                reg_write_enable_r = 1'b1;
                jump_r             = 1'b1;
                imm_src_r          = 3'd3;
            end

            `ITYPEJALR: begin                       // JALR, target = rs1 + imm
                pc_src_r           = 2'd2;
                result_src_r       = 2'd2;
                reg_write_enable_r = 1'b1;
                jump_r             = 1'b1;
                imm_src_r          = 3'd0;
                alu_src_r          = 1'b1;
                alu_control_r      = `ADD;
            end

            `UTYPE: begin                           // LUI, 0 + imm
                reg_write_enable_r = 1'b1;
                imm_src_r          = 3'd2;
                alu_src_r          = 1'b1;
                alu_a_src_r        = 2'd2;
                alu_control_r      = `ADD;
            end

            `UTYPEAUIPC: begin                      // AUIPC, PC + imm
                reg_write_enable_r = 1'b1;
                imm_src_r          = 3'd2;
                alu_src_r          = 1'b1;
                alu_a_src_r        = 2'd1;
                alu_control_r      = `ADD;
            end

            default: ;                              // FENCE, ECALL, EBREAK: nop
        endcase
    end

    assign alu_control      = alu_control_r;
    assign pc_src           = pc_src_r;
    assign result_src       = result_src_r;
    assign write_enable     = write_enable_r;
    assign reg_write_enable = reg_write_enable_r;
    assign func3_data_size  = funct3;
    assign jump             = jump_r;
    assign branch           = branch_r;
    assign imm_src          = imm_src_r;
    assign alu_src          = alu_src_r;
    assign alu_a_src        = alu_a_src_r;

endmodule
