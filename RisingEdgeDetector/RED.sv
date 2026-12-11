`timescale 1ns / 1ps

module ris_edge_det
(
 input logic d_in,
 input logic rst_n,
 input logic clk,
 output logic d_out
);

logic d_in_q; 

always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n)begin
        d_in_q <= 1'b0;
        d_out <= 1'b0;
    end
    else begin
        d_in_q <= d_in;
        d_out <= d_in & ~d_in_q;
    end 
end

endmodule