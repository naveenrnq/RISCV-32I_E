// Data memory: 1K words, byte addressed.
// Stores (SB, SH, SW) write only the addressed bytes on the clock edge.
// Loads (LB, LH, LW, LBU, LHU) read combinationally and pick the addressed
// byte or half word, with sign or zero extension.
module data_memory(
    input  wire        clock,
    input  wire [2:0]  func3,
    input  wire        memoryWriteEnable,
    input  wire [31:0] memoryAddress,
    input  wire [31:0] writeData,
    output wire [31:0] readData
);

    reg [31:0] data_mem [0:1023];
    reg [31:0] readData_r;
    integer i;

    wire [9:0]  word_addr = memoryAddress[11:2];
    wire [1:0]  byte_off  = memoryAddress[1:0];
    wire [31:0] word      = data_mem[word_addr];
    wire [7:0]  byte_sel  = word >> (8 * byte_off);
    wire [15:0] half_sel  = word >> (16 * byte_off[1]);

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            data_mem[i] = 32'd0;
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
        if (memoryWriteEnable) begin
            case (func3)
                3'b000:  data_mem[word_addr][8*byte_off +: 8]       <= writeData[7:0];   // SB
                3'b001:  data_mem[word_addr][16*byte_off[1] +: 16]  <= writeData[15:0];  // SH
                default: data_mem[word_addr]                        <= writeData;        // SW
            endcase
        end
    end

    always @(*) begin
        case (func3)
            3'b000:  readData_r = {{24{byte_sel[7]}}, byte_sel};   // LB
            3'b001:  readData_r = {{16{half_sel[15]}}, half_sel};  // LH
            3'b100:  readData_r = {24'b0, byte_sel};               // LBU
            3'b101:  readData_r = {16'b0, half_sel};               // LHU
            default: readData_r = word;                            // LW
        endcase
    end

    assign readData = readData_r;
endmodule
