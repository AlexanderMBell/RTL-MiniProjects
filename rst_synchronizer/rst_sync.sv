`timescale 1ns/1ps

module rst_sync
(
input logic clk,
input logic rst_n,
output logic rst
);

logic ff1,ff2;

assign rst = ~ff2;

always_ff @(posedge clk or negedge rst_n)begin
    if(~rst_n)begin
        ff1 <= 1'b0;
        ff2 <= 1'b0;
    end
    else begin
        ff1 <= 1'b1;
        ff2 <= ff1;
    end
end

endmodule