`timescale 1ns / 1ps

module sync2 
#(parameter W = 1)
(
    input logic clk_b,
    input logic rst_n,
    input logic [W-1:0] d,
    output logic [W-1:0] q
);

//2 FFs
logic [W-1:0] ff1, ff2;
assign q = ff2;

//synchronizer + async reset
always_ff@(posedge clk_b or negedge rst_n) begin
    if(~rst_n) begin
        ff1 <= '0;
        ff2 <= '0;
    end
    else begin
        ff1 <= d;
        ff2 <= ff1;
    end
end

endmodule