module instruction_memory (
    input  wire [31:0] addr,
    output wire [31:0] instruction
);

    reg [31:0] imem [0:255];
    integer i;

    initial begin
        // unused memory(addi x0, x0, 0)
        for (i = 0; i < 256; i = i + 1)
            imem[i] = 32'h00000013;

        //Setupvalues
        imem[0]  = 32'h00a00093; // addi  x1,  x0, 10
        imem[1]  = 32'hffc00113; // addi  x2,  x0, -4
        imem[2]  = 32'h00200193; // addi  x3,  x0, 2     
        // I type
        imem[3]  = 32'h00209213; 
        imem[4]  = 32'h00512293; 
        imem[5]  = 32'h00513313; 
        imem[6]  = 32'h00f0c393; 
        imem[7]  = 32'h0010d413;
        imem[8]  = 32'h40115493;
        imem[9]  = 32'h0050e513;
        imem[10] = 32'h0060f593; 
        // Rtype
        imem[11] = 32'h00308633;
        imem[12] = 32'h403086b3;
        imem[13] = 32'h00309733;
        imem[14] = 32'h001127b3;
        imem[15] = 32'h00113833;
        imem[16] = 32'h0030c8b3; 
        imem[17] = 32'h0030d933;
        imem[18] = 32'h403159b3; 
        imem[19] = 32'h0030ea33; 
        imem[20] = 32'h0030fab3; 
        //Memory& Branch 
        imem[21] = 32'h00c02023; // sw    x12, 0(x0)    dmem[0] = 12
        imem[22] = 32'h00002b03; // lw    x22, 0(x0)    x22 = 12
        imem[23] = 32'h01660463; // beq   x12, x22, 8   jump to imem[25]
        imem[24] = 32'h06300b93; // addi  x23, x0, 99   skipped (x23 stays 0)
        imem[25] = 32'h00100c13; // addi  x24, x0, 1    x24 = 1
    end

    assign instruction = imem[addr[9:2]];

endmodule
