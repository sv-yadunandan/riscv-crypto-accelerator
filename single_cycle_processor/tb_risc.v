`timescale 1ns / 1ps

module tb_risc;

    reg clk;
    reg rst;
    risc_top dut (
        .clk (clk),
        .rst (rst)
    );

  
    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;

        
        #20;
        rst = 1'b0;

        
        #300;

      
        $stop;
    end

endmodule
