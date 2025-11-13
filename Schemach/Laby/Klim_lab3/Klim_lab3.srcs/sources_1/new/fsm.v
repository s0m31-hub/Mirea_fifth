`timescale 1ns / 1ps

module fsm #(DATA_SIZE = 8) (
input clk,
input reset,
input [DATA_SIZE-1:0] data_in,
input R_I,
output reg [DATA_SIZE-1:0] ddata_out
output reg R_O
    );
localparam S0 = 0, S1 = 1, S2 = 2;
//S0 - start/reset
//S1 - calculaion
//S2 - output

reg [1:0] state;

initial begin
    state <= S0;
end

always @(posedge clk) begin
    if(reset)
        state <= S0
    else begin
    case(state)
        S0:
        begin
            
            state <= S0;
        end
        S1:
        begin

            state <= S2
        end
        S2:
        begin
            R_O <= 1'b1;
        end
    endcase
    end    
end

endmodule
