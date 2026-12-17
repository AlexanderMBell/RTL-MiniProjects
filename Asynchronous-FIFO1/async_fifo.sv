`timescale 1ns / 1ps

module async_fifo
#(parameter WIDTH = 8, DEPTH = 8)
(
    input logic clk_a,
    input logic clk_b,
    input logic wrst_n,
    input logic rrst_n,
    input logic [WIDTH-1:0] w_data,
    input logic w_en,
    input logic r_en,
    output logic [WIDTH-1:0] r_data,
    output logic full,
    output logic empty
);

//Memory
logic [WIDTH-1:0] mem [DEPTH-1:0];

//pointers
logic [$clog2(DEPTH):0] aw_p, ar_p, agw_p, agr_p, sgw_p, sgr_p;

//gray code pointers
always_comb begin
    //write pointer
    agw_p[$clog2(DEPTH)] = aw_p[$clog2(DEPTH)];
    for(int i = 0; i < $clog2(DEPTH); i++)begin
        agw_p[i] = aw_p[i] ^ aw_p[i+1];
    end
    
    //read pointer
    agr_p[$clog2(DEPTH)] = ar_p[$clog2(DEPTH)];
    for(int i = 0; i < $clog2(DEPTH); i++)begin
        agr_p[i] = ar_p[i] ^ ar_p[i+1];
    end
end

//store synchronizer inputs on registers
logic [$clog2(DEPTH):0] ffgw, ffgr;
always_ff @(posedge clk_a or negedge wrst_n) begin
    if(~wrst_n)begin
        ffgw <= '0;
    end
    else begin
        ffgw <= agw_p;
    end
end
always_ff @(posedge clk_b or negedge rrst_n) begin
    if(~rrst_n)begin
        ffgr <= '0;
    end
    else begin
        ffgr <= agr_p;
    end
end

//syncrhonize pointers
logic [$clog2(DEPTH):0] ff1a,ff2a,ff1b,ff2b;
always_ff @(posedge clk_b or negedge rrst_n) begin
    if(~rrst_n)begin
        ff1a <= '0;
        ff2a <= '0;
    end
    else begin
        ff1a <= ffgw;
        ff2a <= ff1a;
    end
end
always_ff @(posedge clk_a or negedge wrst_n) begin
    if(~wrst_n)begin
        ff1b <= '0;
        ff2b <= '0;
    end
    else begin
        ff1b <= ffgr;
        ff2b <= ff1b;
    end
end

//Flags
logic do_w, do_r;
always_comb begin
    //Synchronized Pointers
    sgw_p = ff2a;
    sgr_p = ff2b;
    
    //Full/Empty Flags
    empty = (sgw_p == agr_p);
    full = (agw_p[$clog2(DEPTH):$clog2(DEPTH)-1] == ~(sgr_p[$clog2(DEPTH):$clog2(DEPTH)-1])) && (agw_p[$clog2(DEPTH)-2:0] == sgr_p[$clog2(DEPTH)-2:0]);
    
    //Action drivers
    do_w = w_en & (~full);
    do_r = r_en & (~empty);
end

//Pointer Advancements
always_ff @(posedge clk_a or negedge wrst_n) begin
    if(~wrst_n) begin
        aw_p <= '0;
    end
    else if(do_w) begin
        aw_p <= aw_p + 1;
    end
    else begin
        aw_p <= aw_p;
    end
end
always_ff @(posedge clk_b or negedge rrst_n) begin
    if(~rrst_n) begin
        ar_p <= '0;
    end
    else if(do_r) begin
        ar_p <= ar_p + 1;
    end
    else begin
        ar_p <= ar_p;
    end
end

//Memory Usage
always_ff @(posedge clk_a) begin
    if(do_w)begin
        mem[aw_p[$clog2(DEPTH)-1:0]] <= w_data;
    end
end
always_comb begin
    r_data = mem[ar_p[$clog2(DEPTH)-1:0]];
end

endmodule