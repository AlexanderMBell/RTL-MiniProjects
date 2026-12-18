`timescale 1ns / 1ps

module async_fifo_tb;

parameter WIDTH = 8, DEPTH = 8;
logic clk_a, clk_b, wrst_n, rrst_n, w_en, r_en, full, empty;
logic [WIDTH-1:0] w_data, r_data;
logic [WIDTH-1:0] exp_q [$];

async_fifo inst
(
    .clk_a(clk_a),
    .clk_b(clk_b),
    .wrst_n(wrst_n),
    .rrst_n(rrst_n),
    .w_data(w_data),
    .w_en(w_en),
    .r_en(r_en),
    .r_data(r_data),
    .full(full),
    .empty(empty)
);

//TB variables
always #5 clk_a = ~clk_a;
always #8 clk_b = ~clk_b;
logic full_e, empty_e, do_w, do_r;
int errors = 0;
int r_n, w_n;
logic [WIDTH-1:0] r_data_e;

//Coverage Variablres
int w = 1'b0;
int r = 1'b0;
int w_f = 1'b0;
int r_e = 1'b0;

//WRITE SIDE
task checkA();
    if(~wrst_n)begin
        exp_q.delete();
    end
    else begin
        //Expected Full:
        if(exp_q.size() === DEPTH)begin
            full_e = 1'b1;
        end
        else begin
            full_e = 1'b0;
        end
        
        //do_w:
        if(w_en && ~full)begin
            do_w = 1'b1;
        end
        else begin
            do_w = 1'b0;
        end
        
        //Write side queue manipulation
        if(do_w)begin
            w_n = w_n + 1;
            exp_q.push_back(w_data);
        end
        
        //Writing Coverage:
        if(w_en)begin
            if(full_e)begin
                w_f = 1'b1;
            end
            else begin
                w = 1'b1;
            end
        end
        
        //Compare full flags (if fulle because it depends on actual full)
        if(full_e)begin
            if(full !== full_e)begin
                $display("Full Flag Error");
                errors = errors + 1;
            end
        end
    end
endtask



//READ SIDE
task checkB();
    if(~rrst_n) begin
        exp_q.delete();
        r_data_e = '0;
    end
    else begin
        //Expected Empty:
        if(exp_q.size() === 0)begin
            empty_e = 1'b1;
        end
        else begin
            empty_e = 1'b0;
        end
        
        //do_r
        if(r_en && ~empty)begin
            do_r = 1'b1;
        end
        else begin
            do_r = 1'b0;
        end
        
        //Read side queue manipulation
        if(do_r)begin
            r_n = r_n + 1;
            r_data_e = exp_q[0];
            exp_q.pop_front();
            
            //Compare read values:
            if(r_data_e !== r_data)begin
                $display("%0t DATA exp=%h got=%h qsize=%0d r_n=%0d", $time, r_data_e, r_data, exp_q.size(), r_n);
                errors = errors +1;
            end
        end
        
        //Reading Coverage:
        if(r_en)begin
            if(empty_e)begin
                r_e = 1'b1;
            end
            else begin
                r = 1'b1;
            end
        end
        
        //Compare empty flags (if emptye because it depends on actual empty)
        if(empty_e)begin
            if(empty !== empty_e)begin
                $display("Empty Flag Error");
                errors = errors + 1;
            end
        end
    end
endtask


//Testing
initial begin
clk_a = 0;
clk_b = 0;
w_en = 0;
r_en = 0;
rrst_n = 0;
wrst_n = 0;

//Wait a few edges
repeat(3)begin
    @(negedge clk_a);
    @(negedge clk_b);
end

rrst_n = 1;
wrst_n = 1;

fork
    //write side
    begin
        @(negedge clk_a);
        repeat(250)begin
        w_data = $urandom_range(2**WIDTH-1 , 0);
        w_en = $urandom_range(1, 0);
        checkA();
        @(negedge clk_a);
        end
        w_en = 0;
    end
    //read side
    begin
        repeat(250)begin
        r_en = $urandom_range(1, 0);
        checkB();
        @(negedge clk_b);
        end
        r_en = 0;
    end
join

//Drain
@(negedge clk_b);
while(exp_q.size() !== 0)begin
    w_en = 0;
    r_en = 1;
    checkB();
    @(negedge clk_b);
end

//Error Checks:
if(w_n !== r_n)begin
    $display("Write/Read Counter Error");
    errors = errors + 1;
end

//Coverage Checks:
if(w !== 1)begin
    errors = errors + 1;
    $display("Did not perform write");
end
if(r !== 1)begin
    errors = errors + 1;
    $display("Did not perform read");
end
if(w_f !== 1)begin
    errors = errors + 1;
    $display("Did not attempt write while full");
end
if(r_e !== 1)begin
    errors = errors + 1;
    $display("Did not attempt read while empty");
end

//Display error ammount or pass:
if(errors !== 0)begin
    $display("Fail, %0d Errors",errors);
end
else begin
    $display("Pass");
end
$finish();
end
endmodule