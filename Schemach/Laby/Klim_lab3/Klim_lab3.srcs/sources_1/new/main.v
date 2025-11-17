`timescale 1ns / 1ps
module main(
    input [15:0] SWITCHES,
    input enter, clk, reset_in,
    output [7:0] AN,
    output [6:0] SEG,
    output reg [31:0] NUMBER,
    output r_out
);

reg[7:0] AN_MASK = 8'b11111111;
wire enter_signal;
wire enter_signal_en;
wire reset_signal;
wire reset_signal_en;

reg [15:0] dataIn;
wire [15:0] dataOut;

reg flag;
reg error_flag;

wire R_O;
reg R_I;

debouncer #(128) dbnc(
.clk(clk),
.in_signal(enter),
.clock_enable(1'b1),
.out_signal(enter_signal),
.out_signal_enable(enter_signal_en));

debouncer #(128) dbnc_reset(
.clk(clk),
.in_signal(reset_in),
.clock_enable(1'b1),
.out_signal(reset_signal),
.out_signal_enable(reset_signal_en));

clk_divider #(1024) div(
    .clk(clk),
    .clk_div(clk_div)
);
    
SevenSegmentLED led(
    .AN_MASK(AN_MASK),
    .NUMBER(NUMBER),
    .clk(clk_div),
    .RESET(reset_signal),
    .AN(AN),
    .SEG(SEG)
);

fsm #(4, 4)fsm1 (
    .n(n),
    .clk(clk),
    .reset(reset_signal),
    .R_I(R_I), // todo button_signal_en
    .dataIn(dataIn),
    .dataOut(dataOut),
    .R_O(R_O) // todo
);

initial begin
    NUMBER <= 0;
    dataIn <= 0;
    flag <= 1'b1;
    R_I <= 0;
    error_flag <= 0;
end


integer i;
always@(posedge clk)
begin
    if (reset_signal)
    begin
        NUMBER <= 0;
        AN_MASK <= 8'b1111_1111;
    end
    else begin
        if(enter_signal_en)begin
            R_I <= 1;
            dataIn <= SWITCHES;
        end
        else begin
            if(R_O)begin
                NUMBER <= dataOut;
                AN_MASK <= 8'b11111111;
                AN_MASK = AN_MASK << n;
            end
            R_I <= 0;
        end
    end
end
endmodule