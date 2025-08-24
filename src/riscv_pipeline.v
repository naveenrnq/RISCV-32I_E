`timescale 1ns/1ps

`define RTYPE 7'b011_0011
`define ITYPE 7'b001_0011
`define ITYPELOAD 7'b000_0011
`define STYPE 7'b010_0011
`define BTYPE 7'b110_0011
`define JTYPE 7'b110_1111
`define ITYPEJALR 7'b110_0111
`define UTYPE 7'b011_0111
`define UTYPEAUIPC 7'b001_0111

`define LoadStoreType  3'b000
`define BTypeALU       3'b001
`define RTypeALU       3'b010
`define ITypeALU       3'b011
`define JTypeALU       3'b100
`define ITypeJALR_ALU  3'b101
`define UTypeALU       3'b110
`define UTypeAUIPC_ALU 3'b111

`define ADD  4'b0000
`define SUB  4'b0001
`define AND  4'b0010
`define OR   4'b0011
`define XOR  4'b0100
`define SLL  4'b0101
`define SRL  4'b0110
`define SRA  4'b0111
`define SLT  4'b1000
`define SLTU 4'b1001
`define BEQ  4'b1010
`define BNE  4'b1011
`define BLT  4'b1100
`define BGE  4'b1101
`define BLTU 4'b1110
`define BGEU 4'b1111

`define opcode_itype  3'd0
`define opcode_stype  3'd1
`define opcode_utype  3'd2
`define opcode_jtype  3'd3
`define opcode_btype  3'd4
`define opcode_rtype  3'd5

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

module data_Memory(
    input  wire         clock, 
    input  wire         reset, 
    input wire [2:0]   func3, 
    input  wire         memoryWriteEnable, 
    input  wire [31:0]  memoryAddress, 
    input  wire [31:0]  writeData, 
    output wire [31:0]  readData 
);

    reg [31:0] data_mem [0:1023];
    reg [31:0] readData_r;
    integer i;
    
    initial begin
        data_mem[0] = 32'h0000_0001;
        data_mem[1] = 32'h0000_00FF;
        data_mem[2] = 32'h1234_ABCD;
        data_mem[3] = 32'hDEAD_BEEF;
        data_mem[4] = 32'h8000_0000;
        data_mem[5] = 32'h7FFF_FFFF;
        data_mem[6] = 32'h0000_00AA;
        data_mem[7] = 32'h0000_0F0F;
        data_mem[8] = 32'hFEDC_BA98;
        data_mem[9] = 32'h0000_0010;
    end
  
    always @(posedge clock) begin
        if (reset) begin
            for (i = 0; i < 1024; i = i + 1) begin
                data_mem[i] <= 32'd0;
                readData_r <= 32'd0;
            end
        end else if (memoryWriteEnable) begin
            case (func3)
                3'b000: data_mem[memoryAddress[11:2]] <= {24'b0,  writeData[7:0]};   // SB
                3'b001: data_mem[memoryAddress[11:2]] <= {16'b0, writeData[15:0]};  // SH
                default: data_mem[memoryAddress[11:2]] <= writeData;                          // SW
            endcase
            readData_r <= 32'd0;
        end else begin            
            case (func3)
                3'b000: readData_r <= {{24{data_mem[memoryAddress[11:2]][7]}}, data_mem[memoryAddress[11:2]][7:0]};     // LB
                3'b001: readData_r <= {{16{data_mem[memoryAddress[11:2]][15]}}, data_mem[memoryAddress[11:2]][15:0]};   // LH
                3'b100: readData_r <= {{24{1'b0}}, data_mem[memoryAddress[11:2]][7:0]};                                 // LBU
                3'b101: readData_r <= {{16{1'b0}}, data_mem[memoryAddress[11:2]][15:0]};                               // LHU
                default: readData_r <= data_mem[memoryAddress[11:2]];                                                 // LW
            endcase
        end
    end
    
    assign readData = readData_r;
endmodule

module decode(
    input wire clk,
    input wire rst,
    input wire reg_write_en_w,
    input wire [31:0] instruction_d,
    input wire [31:0] pc_out_d,
    input wire [31:0] pc_plus_out_d,
    input wire [31:0] result_w,
    input wire [4:0] rd_w,
    output wire [31:0] rs1_data_e,
    output wire [31:0] rs2_data_e,
    output wire [31:0] pc_out_e,
    output wire [31:0] pc_plus_out_e,
    output wire [31:0] imm_extend_d,
    output wire [4:0] rd_e,
    output wire pc_src_e,
    output wire write_enable_e,
    output wire alu_src_e,
    output wire branch_e,
    output wire jump_e,
    output wire reg_write_en_e,
    output wire [3:0] alu_control_e,
    output wire [2:0] func3_data_size_e,
    output wire [1:0] result_src_e,
    output wire [4:0] rs1_e,
    output wire [4:0] rs2_e
);

    wire imm_src;
    wire [31:0] imm_out_r;
    wire [31:0] rs1_data_r, rs2_data_r;
    wire [1:0] pc_src_r, result_src_r;
    wire write_enable_r, alu_src_r;
    wire [3:0] alu_control_r;
    wire [2:0] func3_data_size_r, imm_src_r;
    wire reg_write_en_r, jump_r, branch_r;

    wire [31:0] pc_out_r, pc_plus_out_r;

    wire [31:0] rs1_data_d, rs2_data_d;

    wire [4:0] rd_d = rd_w[11:7];
    wire [4:0] rs1d = instruction_d[19:15];
    wire [4:0] rs2d = instruction_d[24:20];

    imm_extend imm_ext(
        .inst(instruction_d),
        .imm_sel(imm_src),
        .imm(imm_out_r)
    );

    reg_file regf(
        .clk(clk),
        .rst(rst),
        .we(reg_write_w),
        .write_data(result_w),
        .inst(instruction_d),
        .read_data1(rs1_data_r),
        .read_data2(rs2_data_r)
    );

    control_unit ctrl_unit(
        .inst(instruction_d),
        .pc_src(pc_src_r),
        .result_src(result_src_r),
        .write_enable(write_enable_r),
        .alu_control(alu_control_r),
        .imm_src(imm_src_r),
        .reg_write_enable(reg_write_en_r),
        .func3_data_size(func3_data_size_r),
        .jump(jump_r),
        .branch(branch_r),
        .alu_src(alu_src_r)
    );

    d_ff imm_ff(.d(imm_out_r), .clk(clk), .rst(rst), .y(imm_extend_d));
    d_ff reg1_ff(.d(rs1_data_r), .clk(clk), .rst(rst), .y(rs1_data_e));
    d_ff reg2_ff(.d(rs2_data_r), .clk(clk), .rst(rst), .y(rs2_data_e));
    d_ff pc_src_ff(.d(pc_src_r), .clk(clk), .rst(rst), .y(pc_src_e));
    d_ff result_src_ff(.d(result_src_r), .clk(clk), .rst(rst), .y(result_src_e));
    d_ff write_enable_ff(.d(write_enable_r), .clk(clk), .rst(rst), .y(write_enable_e));
    d_ff alu_control_ff(.d(alu_control_r), .clk(clk), .rst(rst), .y(alu_control_e));
    d_ff imm_src_ff(.d(imm_src_r), .clk(clk), .rst(rst), .y(alu_src_e));
    d_ff reg_write_en_ff(.d(reg_write_en_r), .clk(clk), .rst(rst), .y(reg_write_en_e));
    d_ff jump_ff(.d(jump_r), .clk(clk), .rst(rst), .y(jump_e));
    d_ff branch_ff(.d(branch_r), .clk(clk), .rst(rst), .y(branch_e));
    d_ff pc_out_ff(.d(pc_out_d), .clk(clk), .rst(rst), .y(pc_out_e));
    d_ff pc_plus_ff(.d(pc_plus_d), .clk(clk), .rst(rst), .y(pc_plus_out_e));
    d_ff rd_d_ff(.d(rd_d), .clk(clk), .rst(rst), .y(rd_e));
    d_ff rs1_ff(.d(rs1d), .clk(clk), .rst(rst), .y(rs1_e));
    d_ff rs2_ff(.d(rs2d), .clk(clk), .rst(rst), .y(rs2_e));

endmodule

module execute(
    input wire clk,
    input wire rst,
    input wire reg_write_e,
    input wire mem_write_e,
    input wire pc_src_e,
    input wire branch_e,
    input wire [2:0] alu_control_e,
    input wire [1:0] result_src_e,
    input wire alu_src_e,
    input wire [31:0] rs1_e,
    input wire [31:0] rs2_e,
    input wire [31:0] rs1_data_e,
    input wire [31:0] rs2_data_e,
    input wire [31:0] pc_out_e,
    input wire [31:0] imm_data_e,
    input wire [31:0] pc_plus_out_e,
    input wire [2:0] forward_a,
    input wire [2:0] forward_b,
    input wire [4:0] rd_e,
    input wire [31:0] final_result,
    input wire [31:0] alu_result_3,

    output wire reg_write_m,
    output wire mem_write_m,
    output wire pc_src_out,
    output wire branch_out,
    output wire [1:0] result_src_m,
    output wire [31:0] alu_output_m,
    output wire [31:0] write_data_m,
    output wire [31:0] pc_plus_out_m,
    output wire [31:0] pc_target_m,
    output wire [31:0] rs1_2,
    output wire [31:0] rs2_2,
    output wire [4:0] rd_m
);

    wire [31:0] write_data_r;
    wire [31:0] src_b_e;
    wire [31:0] alu_output_r, forward_a_output;

    mux3x1 mux_alu_src1(
        .in1(rs1_data_e),
        .in2(final_result),
        .in3(alu_result_3),
        .sel(forward_a),
        .y(forward_a_output)
    );

    mux3x1 mux_write_data(
        .in1(rs2_data_e),
        .in2(final_result),
        .in3(alu_result_3),
        .sel(forward_b),
        .y(write_data_r)
    );

    mux2x1 mux_alu_src2(
        .in1(write_data_r),
        .in2(imm_data_e),
        .sel(alu_src_e),
        .y(src_b_e)
    );

    alu alu_unit(
        .in1(forward_a_output),
        .in2(src_b_e),
        .alu_control(alu_control_e),
        .alu_output(alu_output_r),
        .branch(pc_src_e)
    );

    d_ff dff_reg_write(
        .d(reg_write_e),
        .clk(clk),
        .rst(rst),
        .y(reg_write_m)
    );

    d_ff dff_result_src(
        .d(result_src_e),
        .clk(clk),
        .rst(rst),
        .y(result_src_m)
    );

    d_ff dff_mem_write(
        .d(mem_write_e),
        .clk(clk),
        .rst(rst),
        .y(mem_write_m)
    );

    d_ff dff_alu_output(
        .d(alu_output_r),
        .clk(clk),
        .rst(rst),
        .y(alu_output_m)
    );

    d_ff dff_write_data(
        .d(rs2_data_e),
        .clk(clk),
        .rst(rst),
        .y(write_data_m)
    );

    d_ff dff_pc_plus_out(
        .d(pc_plus_out_e),
        .clk(clk),
        .rst(rst),
        .y(pc_plus_out_m)
    );

    d_ff rde(
        .d(rd_e),
        .clk(clk),
        .rst(rst),
        .y(rd_m)
    );

    assign pc_target_m = pc_out_e + imm_data_e;
    assign rs1_e = rs1_2;
    assign rs2_e = rs2_2;
    assign branch_e = branch_out;

endmodule

module fetch(
    input wire pc_src, clk, rst,
    input wire [31:0] pc_target,
    output wire [31:0] inst_mem_out_1, pc_out_1, pc_plus_out_1
);

    wire [31:0] pc_next, pc_plus4_r, inst_mem_out_r, alu_result;
    wire [31:0] pc_out_r;

    mux4x1 pcback(.in1(pc_plus4_r), .in2(pc_target), .in3({alu_result, 1'b0}), .in4(32'd0), .sel(pc_src), .y(pc_next));
    program_counter pc(.pc_in(pc_next), .clk(clk), .reset(rst), .pc_out(pc_out_r));
    inst_memory imem(.clk(clk), .rst(rst), .inst_addr(pc_out_r), .inst(inst_mem_out_r));
    pc_increment pc_inc(.pc4_in(pc_out_r), .pc4_out(pc_plus4_r));

    d_ff pc_ff(.d(pc_out_r), .clk(clk), .rst(rst), .y(pc_out_1));
    d_ff inst_ff(.d(inst_mem_out_r), .clk(clk), .rst(rst), .y(inst_mem_out_1));
    d_ff pc_plus_ff(.d(pc_plus4_r), .clk(clk), .rst(rst), .y(pc_plus_out_1));

endmodule

module hazard(
    input  wire  rst,
    input  wire  reg_write_m,
    input  wire  reg_write_w,
    input  wire [4:0]  rd_m,
    input  wire [4:0]  rd_w,
    input  wire [4:0]  rs1_e,
    input  wire [4:0]  rs2_e,
    output wire [1:0]  forward_a,
    output wire [1:0]  forward_b
);

    assign forward_a = (~rst)  ? 2'b00 :
                       (reg_write_m && (rd_m!=5'd0) && (rd_m==rs1_e)) ? 2'b10 :
                       (reg_write_w && (rd_w!=5'd0) && (rd_w==rs1_e)) ? 2'b01 : 2'b00;
                        
    assign forward_b = (~rst)  ? 2'b00 :
                       (reg_write_m && (rd_m!=5'd0) && (rd_m==rs2_e)) ? 2'b10 :
                       (reg_write_w && (rd_w!=5'd0) && (rd_w==rs2_e)) ? 2'b01 : 2'b00;

endmodule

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

module mux2x1(
    input [31:0] in1, in2,
    input sel,
    output [31:0] y
);

    assign y = (sel == 0) ? in1 : in2;

endmodule

module mux3x1(
    input wire [31:0] in1, in2, in3,
    input wire [1:0] sel,
    output wire [31:0] y
    );

    reg [31:0] y_r;

    always @(*) begin
        case(sel)
            2'b00: y_r = in1;
            2'b01: y_r = in2;
            2'b10: y_r = in3;
            default: y_r = in1; // Default case
        endcase
    end

    assign y = y_r;
    
endmodule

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

module pc_increment(
    input [31:0] pc4_in,
    output wire [31:0] pc4_out
    );

    assign pc4_out = pc4_in + 32'd4;
         
endmodule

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

module reg_file(
    input wire clk,
    input wire rst,
    input wire we, // write enable
    input wire [31:0] write_data,
    input wire [31:0] inst,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

    wire [4:0] read_addr1 = inst[19:15];
    wire [4:0] read_addr2 = inst[24:20];
    wire [4:0] write_addr = inst[11:7];

    reg [31:0] GPR [31:0];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                GPR[i] <= 32'd0;
        end else begin
            if (we && write_addr != 5'd0)
                GPR[write_addr] <= write_data;
            // x0 is always hardwired to zero
            GPR[0] <= 32'd0;
        end
    end

    assign read_data1 = (read_addr1 == 0) ? 32'd0 : GPR[read_addr1];
    assign read_data2 = (read_addr2 == 0) ? 32'd0 : GPR[read_addr2];

endmodule

module write_back_cycle(
    input wire [31:0] alu_result_out_w,
    input wire [31:0] read_data_w,
    input wire [31:0] pc_plus_out_w,
    input wire [4:0] rd_out_w,
    input wire reg_write_w,
    input wire result_src_w,
    output wire [31:0] final_result,
    output wire [4:0] rd_w,
    output wire reg_write_out_w
);

    mux4x1 mux_write_back(
        .in1(alu_result_out_w),
        .in2(read_data_w),
        .in3(pc_plus_out_w),
        .in4(32'b0),
        .sel(result_src_w),
        .y(final_result)
    );

    assign rd_w = rd_out_w; 
    assign reg_write_out_w = reg_write_w;

endmodule

module riscv_pipeline(
    input wire clk,
    input wire rst,
    output wire [31:0] final_result
    );      

    wire [31:0] pc_target_m, pc_out_1, pc_plus_out_1;
    wire [31:0] inst_mem_out_1;
    wire reg_write_out_w, write_enable_e, alu_src_e, branch_e, jump_e, reg_write_en_e;
    wire pc_src_out;
    wire [31:0] rs1_data_e, rs2_data_e, imm_extend_d, pc_out_e, pc_plus_out_e;
    wire [4:0] rd_e;
    wire [3:0] alu_control_e;
    wire [2:0] func3_data_size_e;
    wire [1:0] result_src_e;
    wire [4:0] rs1_e, rs2_e;
    wire [31:0] alu_result_3;
    wire mem_write_m;
    wire [31:0] alu_output_m;
    wire [4:0] rs1_2, rs2_2;
    wire [31:0] pc_plus_out_m;

    fetch fetch_unit(
        .pc_src(pc_src_out),
        .clk(clk),
        .rst(rst),
        .pc_target(pc_target_m),
        .inst_mem_out_1(inst_mem_out_1),
        .pc_out_1(pc_out_1),
        .pc_plus_out_1(pc_plus_out_1)
    );

    decode decode_unit(
        .clk(clk),
        .rst(rst),
        .reg_write_en_w(reg_write_out_w),
        .instruction_d(inst_mem_out_1),
        .pc_out_d(pc_out_1),
        .pc_plus_out_d(pc_plus_out_1),
        .result_w(final_result),
        .rd_w(rd_w),
        .rs1_data_e(rs1_data_e),
        .rs2_data_e(rs2_data_e),
        .pc_out_e(pc_out_e),
        .pc_plus_out_e(pc_plus_out_e),
        .imm_extend_d(imm_extend_d),
        .rd_e(rd_e),
        .pc_src_e(pc_src_e),
        .write_enable_e(write_enable_e),
        .alu_src_e(alu_src_e),
        .branch_e(branch_e),
        .jump_e(jump_e),
        .reg_write_en_e(reg_write_en_e),
        .alu_control_e(alu_control_e),
        .func3_data_size_e(func3_data_size_e),
        .result_src_e(result_src_e),
        .rs1_e(rs1_e),
        .rs2_e(rs2_e)
    );

    execute execute_unit(
        .clk(clk),
        .rst(rst),
        .reg_write_e(reg_write_en_e),
        .mem_write_e(write_enable_e),
        .pc_src_e(pc_src_e),
        .branch_e(branch_e),
        .alu_control_e(alu_control_e),
        .result_src_e(result_src_e),
        .alu_src_e(alu_src_e),
        .rs1_data_e(rs1_data_e),
        .rs2_data_e(rs2_data_e),
        .pc_out_e(pc_out_e),
        .imm_data_e(imm_extend_d),
        .pc_plus_out_e(pc_plus_out_e),
        .final_result(final_result),
        .alu_result_3(alu_result_3),
        .reg_write_m(reg_write_m),
        .mem_write_m(mem_write_m),
        .pc_src_out(pc_src_out),
        .branch_out(branch_out),
        .result_src_m(result_src_m),
        .alu_output_m(alu_output_m),
        .write_data_m(write_data_m),
        .pc_plus_out_m(pc_plus_out_m),
        .pc_target_m(pc_target_m),
        .rs1_2(rs1_2),
        .rs2_2(rs2_2),
        .rd_m(rd_m)
    );

    data_memory data_memory_unit(
        .clk(clk),
        .rst(rst),
        .reg_write_m(reg_write_m),
        .mem_write_m(mem_write_m),
        .result_src_m(result_src_m),
        .alu_output_m(alu_output_m),
        .write_data_m(write_data_m),
        .pc_plus_out_m(pc_plus_out_m),
        .rd_m(rd_m),
        .read_data_w(read_data_w),
        .alu_result_out_w(alu_result_out_w),
        .pc_plus_out_w(pc_plus_out_w_r),
        .rd_out_w(rd_out_w),
        .result_src_w(result_src_w),
        .reg_write_w(reg_write_out_w)
    );

    write_back_cycle write_back_cycle_unit(
        .alu_result_out_w(alu_result_out_w),
        .read_data_w(read_data_w),
        .pc_plus_out_w(pc_plus_out_w_r),
        .rd_out_w(rd_out_w),
        .reg_write_w(reg_write_out_w),
        .result_src_w(result_src_w),
        .final_result(final_result),
        .rd_w(rd_w),
        .reg_write_out_w(reg_write_out_w)
    );

    hazard hazard_unit(
        .rst(rst),
        .reg_write_m(reg_write_m),
        .reg_write_w(reg_write_out_w),
        .rd_m(rd_m),
        .rd_w(rd_w),
        .rs1_e(rs1_e),
        .rs2_e(rs2_e),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

endmodule