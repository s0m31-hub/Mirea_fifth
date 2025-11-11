`timescale 1ns / 1ps

module tb_clk_divider;

    // Parameters
    parameter CNTR_WDT = 8;
    parameter CLK_PERIOD = 10; // 100 MHz clock
    
    // Inputs
    reg clk;
    reg rst;
    reg [CNTR_WDT-1:0] div;
    
    // Outputs
    wire clk_div;
    
    // Instantiate the Unit Under Test (UUT)
    clk_divider #(
        .CNTR_WDT(CNTR_WDT)
    ) uut (
        .clk(clk),
        .rst(rst),
        .div(div),
        .clk_div(clk_div)
    );
    
    // Clock generation
    always #(CLK_PERIOD/2) clk = ~clk;
    
    // Test sequence
    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 1;
        div = 8'd1;
        
        // Wait for global reset
        #100;
        
        // Release reset
        rst = 0;
        #100;
        
        // Test case 1: Divide by 4
        $display("Test 1: Division by 4");
        div = 8'd4;
        #400;
        
        // Test case 2: Divide by 8
        $display("Test 2: Division by 8");
        div = 8'd8;
        #800;
        
        // Test case 3: Divide by 16
        $display("Test 3: Division by 16");
        div = 8'd16;
        #1600;
        
        // Test case 4: Reset test
        $display("Test 4: Reset test");
        rst = 1;
        #100;
        rst = 0;
        #200;
        
        // Test case 5: Division by 2 (minimum division)
        $display("Test 5: Division by 2");
        div = 8'd2;
        #200;
        
        // Test case 6: Division by 255 (maximum for 8-bit)
        $display("Test 6: Division by 255");
        div = 8'd255;
        #2550;
        
        $display("All tests completed");
        $finish;
    end
    
    // Monitoring
    initial begin
        $monitor("Time = %0t, clk = %b, rst = %b, div = %d, counter = %d, clk_div = %b", 
                 $time, clk, rst, div, uut.counter, clk_div);
    end
    
    // Waveform dump for Vivado
    
endmodule