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