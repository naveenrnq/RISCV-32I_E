// 32 x 32-bit register file, x0 hardwired to zero.
// A write in the same cycle as a read of the same register is passed
// straight through, so write back and decode can share a cycle.
module reg_file(
    input  wire        clk,
    input  wire        rst,
    input  wire        we,          // write enable
    input  wire [4:0]  read_addr1,
    input  wire [4:0]  read_addr2,
    input  wire [4:0]  write_addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

    reg [31:0] GPR [31:0];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                GPR[i] <= 32'd0;
        end else if (we && write_addr != 5'd0) begin
            GPR[write_addr] <= write_data;
        end
    end

    assign read_data1 = (read_addr1 == 5'd0) ? 32'd0 :
                        (we && write_addr == read_addr1) ? write_data : GPR[read_addr1];
    assign read_data2 = (read_addr2 == 5'd0) ? 32'd0 :
                        (we && write_addr == read_addr2) ? write_data : GPR[read_addr2];

endmodule
