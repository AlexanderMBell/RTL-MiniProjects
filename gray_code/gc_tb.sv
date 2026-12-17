`timescale 1ns / 1ps

module gc_tb;

logic [2:0] x,z;

gc inst
(
    .x(x),
    .z(z)
);

initial begin
    x = 3'b000;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b001;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b010;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b011;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b100;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b101;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b110;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    #5;
    
    x = 3'b111;
    #1;
    $display("x=%3b, z=%3b",x,z);
    
    $finish();
end

endmodule