`timescale 1ns / 1ps

module seq1011_tb;

logic clk, rst_n, x, z;

always #5 clk = ~clk;

seq1011 inst
(
    .clk(clk),
    .rst_n(rst_n),
    .x(x),
    .z(z)
);

initial begin
    clk = 0;
    rst_n = 0;          // reset ON
    x = 0;
    @(negedge clk);
    @(negedge clk);
    rst_n = 1;          // reset OFF
    $display("start: state=%s z=%0d", inst.state.name(), z);

    x = 1; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 0; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 1; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 1; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 0; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 1; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 1; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);
    x = 0; @(negedge clk); $display("x=%0d -> state=%s z=%0d", x, inst.state.name(), z);

    $finish();
end

endmodule