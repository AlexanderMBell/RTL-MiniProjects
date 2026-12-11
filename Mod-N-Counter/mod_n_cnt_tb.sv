`timescale 1ns / 1ps

module mod_n_cnt_tb;

parameter N = 5;
logic rst_n, clk, en, wrap;
logic [$clog2(N)-1:0] count;

mod_n_cnt #(.N(N)) inst
(
    .rst_n(rst_n),
    .clk(clk),
    .en(en),
    .wrap(wrap),
    .count(count)
);

int errors = 0;
int tests = 0;
always #5 clk = ~clk;
logic wrap_e;
logic [$clog2(N)-1:0] count_e;
bit cov [N][2];


//compare calc vs expected
task check;
    if(rst_n)begin
        cov[count_e][en] = 1;
    end
    //generate expected
    if(~rst_n)begin
        count_e = '0;
    end
    else if((count_e == N-1) && en)begin
        count_e = '0;
    end
    else if(en)begin
        count_e = count_e + 1;
    end
    wrap_e = (count_e == N-1) & en;
    
    //compare to calcs
    if((count !== count_e) || (wrap !== wrap_e))begin
        errors = errors + 1;
        $display("Error at test: %0d, count = %0d wrap = %0d, Expected(%0d,%0d)",tests,count,wrap,count_e,wrap_e);
    end
    tests = tests + 1;
endtask

//Setting values
initial begin
    clk = 0;
    rst_n = 0;
    en = 0;
    #1;
    check();
    #1;
    rst_n =1;

    //set enable to a random value each time.
    for(int i = 0; i<100; i++)begin
        en = $urandom_range(1, 0);
        @(negedge clk);
        check();
    end
    
    #1
    if(count == 0)begin
        en = 1;
        @(negedge clk);
        check();
    end
    #1
    rst_n = 0;
    #1
    check();
    #1
    rst_n = 1;
    
    for(int i = 0; i<100; i++)begin
        en = $urandom_range(1, 0);
        @(negedge clk);
        check();
    end
    
    for(int i =0 ; i<(N); i++)begin
        for(int j = 0; j<2; j++)begin
            if(cov[i][j] == 0)begin
                errors = errors + 1;
                $display("count = %0d, enable = %0d was never hit",i,j);
            end
        end 
    end
    
    if(errors !== 0)begin
        $display("Fail");
    end
    else begin
        $display("Pass");
    end
    $finish();
end
endmodule