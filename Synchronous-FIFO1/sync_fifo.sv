`timescale 1ns/1ps

module sync_fifo
#(parameter WIDTH = 8, DEPTH = 8)
(
    input logic clk,
    input logic rst_n,
    input logic wrt_en,
    input logic rd_en,
    input logic [WIDTH-1:0] wrt_data,
    output logic [WIDTH-1:0] rd_data,
    output logic full,
    output logic empty
);

logic [WIDTH-1:0] mem [DEPTH-1:0];
logic [$clog2(DEPTH):0] wrt_ptr, rd_ptr;
logic do_wrt, do_rd;

always_comb begin

    full = (wrt_ptr[$clog2(DEPTH)] != rd_ptr[$clog2(DEPTH)]) & (wrt_ptr[$clog2(DEPTH)-1:0] == rd_ptr[$clog2(DEPTH)-1:0]);
    empty = (wrt_ptr == rd_ptr);
    
    do_wrt = wrt_en & (~full);
    do_rd = rd_en & (~empty);
    
    rd_data = mem[rd_ptr[$clog2(DEPTH)-1:0]];   
     
end

always_ff@(posedge clk or negedge rst_n)begin
    
    if(~rst_n)begin
        wrt_ptr <= '0;
        rd_ptr <= '0;
    end
    
    else begin
    //Write Data
        if(do_wrt)begin
            wrt_ptr <= wrt_ptr + 1;
        end
        
        //Read Data
        if(do_rd)begin
            rd_ptr <= rd_ptr +1;
        end
    end
end

always_ff@(posedge clk)begin
    if(do_wrt)begin
         mem[wrt_ptr[$clog2(DEPTH)-1:0]] <= wrt_data;
    end
end

endmodule