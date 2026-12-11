`timescale 1ns / 1ps

module mod_n_cnt
#(parameter N = 5)
(
 input logic clk,
 input logic rst_n,
 input logic en,
 output logic wrap,
 output logic [$clog2(N)-1:0] count
 );
 
 assign wrap = (count == N-1) & en;
 
 always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n)begin
        count <= '0;
    end
    else if(wrap)begin
        count <= '0;
    end
    else if(en)begin
        count <= count + 1;
    end
end

endmodule