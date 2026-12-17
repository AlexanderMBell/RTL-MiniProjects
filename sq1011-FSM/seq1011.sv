`timescale 1ns / 1ps

module seq1011
(
input logic clk,
input logic rst_n,
input logic x,
output logic z
);

typedef enum logic [2:0] {IDLE, S1, S10, S101, S1011} state_t;
state_t state,next;

always_comb begin
    next = state;
    z = 0;
    case(state)
    IDLE:
    if(x) begin
        next = S1;
        z = 0;
    end
    else begin
        next = IDLE;
        z = 0;
    end
    S1: 
    if(~x) begin
        next = S10; 
        z = 0;
    end
    else begin
        next = S1;
        z = 0;
    end
    S10: 
    if(x) begin
        next = S101;
        z = 0;
    end
    else begin
         next = IDLE;
         z = 0;
    end
    S101: 
    if(x) begin
        next = S1011;
        z = 0;
    end
    else begin
        next = S10;
        z = 0;
    end
    S1011:
    if(x) begin
        next = S1;
        z = 1;
    end
    else begin
        next = S10;
        z = 1;
    end
    
    endcase
end

always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        state <= IDLE;
    end
    else begin
        state <= next; 
    end
end

endmodule