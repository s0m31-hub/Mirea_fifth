`timescale 1ns / 1ps

module fsm#(NUM_SIZE = 16)(
input [NUM_SIZE-1:0] dataIn,
input R_I,
input reset,
input clk,
output reg [NUM_SIZE-1:0] dataOut,
output reg R_O
);

localparam RESET   = 2'b00;
localparam CALCULATE = 2'b01;
localparam OUTPUT = 2'b10;

localparam [31:0] MAGIC_NUMBER = 32'h5f3759df;
localparam ITERATIONS = 3;

reg [1:0] state;
reg [NUM_SIZE-1:0] result;
reg sign_bit;
reg [NUM_SIZE-1:0] abs_num;

reg [NUM_SIZE-1:0] temp_num;
reg [NUM_SIZE-1:0] y;
reg [NUM_SIZE-1:0] y2;
reg [NUM_SIZE*2-1:0] product;

initial begin
    result <= 0;
    R_O <= 0;
    state <= RESET;
    dataOut <= 0;
end

integer i;
always@(posedge clk)begin
    case (state)
        RESET:
        begin
            state <= CALCULATE;
        end
        CALCULATE:begin
            sign_bit = dataIn[NUM_SIZE-1];
            abs_num = sign_bit ? ~dataIn : dataIn;
            
            temp_num = abs_num;
        
            // ѕервое приближение (знаменитый трюк из Quake III)
            y = MAGIC_NUMBER - (temp_num >> 1);
            
            // ”точн€ющие итерации методом Ќьютона
            for (i = 0; i < ITERATIONS; i = i + 1) begin
                y2 = (y >> 1);
                product = y2 * y2;
                product = product * temp_num;
                product = product >> 16;
                y = y + y - product;
            end
            result = y;
            state <= OUTPUT;
        end
        OUTPUT: begin
            R_O <= 1'b1;
            dataOut <= result;
        end
        default: state <= RESET;
    endcase
end

always@(posedge clk or posedge reset)begin
    if(reset)state <= RESET;
end

endmodule
