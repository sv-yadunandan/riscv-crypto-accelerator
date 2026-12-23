module pc(input wire rst,input wire clk,input wire [31:0]pc_next,output reg [31:0]pc_out);

always @(posedge clk or posedge rst)begin
    if(rst)
    pc_out<=32'd0;
    else
    pc_out<=pc_next;

end
endmodule