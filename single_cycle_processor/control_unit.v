module control_unit(input wire [6:0]opcode,output reg alu_src,output reg mem_to_reg,output reg reg_write,output reg mem_read,output reg mem_write,output reg branch, output reg [1:0] alu_op);

always @(*)begin 
alu_src = 1'b0;
mem_to_reg = 1'b0;
reg_write = 1'b0;
mem_read =1'b0;
mem_write = 1'b0;
branch = 1'b0;
alu_op = 2'b00;

case(opcode)
7'b0110011: begin // R-Type
reg_write = 1'b1;
alu_op    = 2'b10;
end

7'b0010011: begin // I-Type ALU
alu_src   = 1'b1;
reg_write = 1'b1;
alu_op    = 2'b11;
end

7'b0000011: begin // lw
alu_src    = 1'b1;
mem_to_reg = 1'b1;
reg_write  = 1'b1;
mem_read   = 1'b1;
alu_op     = 2'b00;
end

7'b0100011: begin // sw
alu_src   = 1'b1;
mem_write = 1'b1;
alu_op    = 2'b00;
end

7'b1100011: begin // beq
branch = 1'b1;
alu_op = 2'b01;
end
endcase
end

endmodule