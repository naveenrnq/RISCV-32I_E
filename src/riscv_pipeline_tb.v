module riscv_pipeline_tb;

    // Parameters
    reg clk;
    reg rst;
    wire [31:0] final_result;

    // Instantiate the RISC-V pipeline processor
    riscv_pipeline uut (
        .clk(clk),
        .rst(rst),
        .final_result(final_result)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10 time units period
    end

    // Test stimulus
    initial begin
        // Initialize reset
        rst = 1;
        #10;
        rst = 0;

        // Add your test cases here
        // Example: Load instructions into memory, apply inputs, check outputs
        
        


        // Finish simulation after some time
        #1000;
        $finish;
    end

    // Monitor outputs
    initial begin
        $monitor("Time: %0t | Final Result: %h", $time, final_result);
    end

endmodule