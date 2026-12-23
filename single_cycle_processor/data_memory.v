module data_memory(input wire clk ,input wire mem_read,input wire mem_write, input wire [31:0] addr ,input wire [31:0] write_data, output wire [31:0] read_data );

reg [31:0] dmem[0:255];
integer i;

initial begin 
    for(i=0;i<256;i=i+1)
    dmem[i]=32'd0;
end
always @(posedge clk)begin
    if(mem_write)
    dmem[addr[9:2]]<=write_data;
end
assign read_data=mem_read?dmem[addr[9:2]]:32'd0;

endmodule