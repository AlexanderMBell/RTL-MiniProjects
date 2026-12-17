`timescale 1ns / 1ps 

module gc
(
    input logic [2:0] x,
    output logic [2:0] z
);

    assign z[2] = x[2];
    assign z[1] = x[2] ^ x[1];
    assign z[0] = x[1] ^ x[0]; 
    
endmodule