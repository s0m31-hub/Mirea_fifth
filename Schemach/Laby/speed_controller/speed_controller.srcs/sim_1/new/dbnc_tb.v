`timescale 1ns / 1ps
module dbnc_tb;
    reg[15:0] SWITCHES = 0;
    reg clk = 0;
    reg button = 0;
    reg speed_up = 0;
    reg speed_down = 0;
    reg button_reset = 0;
    wire[7:0] AN;
    wire[6:0] SEG;
    wire[31:0] NUMBER;
    wire r_out;
//    wire speed_up;
//    wire speed_down;
    wire button_reset_en;
    main cntlr(
        .SWITCHES(SWITCHES),
        .speed_up(speed_up),
        .speed_down(speed_down),
        .clk(clk),
        .button_reset_in(button_reset),
        .AN(AN),
        .NUMBER(NUMBER),
        .SEG(SEG),
        .r_out(r_out)
    );
    always #5 clk = ~clk;
    
    task button_press;
    begin
        repeat($urandom_range(50,0))
        begin
            button = $random;
            #3;
        end
        button = 1;
        #1000;
        
        repeat($urandom_range(50,0))
        begin
            button = $random;
            #3;
        end
        button = 0;
        #8000;
    end 
    endtask
    
    task spd_up;
    begin
        repeat($urandom_range(50,0))
        begin
            speed_up = $random;
            #3;
        end
        speed_up = 1;
        #1000;
        
        repeat($urandom_range(50,0))
        begin
            speed_up = $random;
            #3;
        end
        speed_up = 0;
        #8000;
    end 
    endtask
    
    task spd_down;
    begin
        repeat($urandom_range(50,0))
        begin
            speed_down = $random;
            #3;
        end
        speed_down = 1;
        #1000;
        
        repeat($urandom_range(50,0))
        begin
            speed_down = $random;
            #3;
        end
        speed_down = 0;
        #8000;
    end 
    endtask
    
    task button_reset_press;
    begin
        repeat($urandom_range(50,0))
        begin
            button_reset = $random;
            #3;
        end
        button_reset = 1;
        #1000;
        
        repeat($urandom_range(50,0))
        begin
            button_reset = $random;
            #3;
        end
        button_reset = 0;
        #8000;
    end 
    endtask
    
    initial
    begin
        $srandom(35000);
        
        SWITCHES = 4'd9;
        spd_up;
        
        SWITCHES = 4'd7;
        spd_up;
        
        SWITCHES = 4'd3;
        spd_up;
        
        SWITCHES = 4'd1;
        spd_up;
        
//        #2000
//        SWITCHES = 4'd9;
//        button = 1;
//        #10
//        button = 0;
        
//        #2000
//        SWITCHES = 4'd7;
//        button = 1;
//        #10
//        button = 0;
        
//        #2000
//        SWITCHES = 4'd3;
//        button = 1;
//        #10
//        button = 0;
        
//        #2000
//        SWITCHES = 4'd1;
//        button = 1;
//        #10
//        button = 0;
    end
endmodule