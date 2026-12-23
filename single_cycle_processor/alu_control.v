module alu_control (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    output reg  [3:0] alu_ctrl
);
always @(*) begin
case (alu_op)
    2'b00: alu_ctrl = 4'b0000; // lw, sw 
    2'b01: alu_ctrl = 4'b0001; // beq

    2'b10, 2'b11: begin
        case (funct3)
            3'b000:  alu_ctrl = (alu_op == 2'b10 && funct7==7'b0100000) ? 4'b0001 : 4'b0000; // sub / add, addi
            3'b001:  alu_ctrl = 4'b0010; // sll, slli
            3'b010:  alu_ctrl = 4'b0011; // slt, slti
            3'b011:  alu_ctrl = 4'b0100; // sltu, sltiu
            3'b100:  alu_ctrl = 4'b0101; // xor, xori
            3'b101:  alu_ctrl = (funct7==7'b0100000)? 4'b0111 : 4'b0110; // sra, srai / srl, srli
            3'b110:  alu_ctrl = 4'b1000; // or, ori
            3'b111:  alu_ctrl = 4'b1001; // and, andi
            default: alu_ctrl = 4'b0000;
        endcase
       end

       default: alu_ctrl = 4'b0000;
   endcase
end

endmodule
