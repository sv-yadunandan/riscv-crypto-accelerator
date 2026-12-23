module risc_top(input clk,input rst);
wire [31:0] pc_next,pc_out,pc_plus_4,pc_branch;
wire pc_src;
wire [31:0] instruction;
wire [31:0] imm_out,read_data1,read_data2,mem_read_data,wb_data;

wire alu_src,mem_to_reg,reg_write,mem_read,mem_write,branch;
wire [1:0]alu_op;
wire [3:0]alu_ctrl;
wire zero;
wire [31:0]alu_result;
wire [31:0]alu_in_b;

assign pc_plus_4= pc_out+32'd4;
assign pc_branch= pc_out+imm_out;
assign pc_src=branch&zero;
assign pc_next=pc_src?pc_branch:pc_plus_4;

assign alu_in_b = alu_src?imm_out:read_data2;
assign wb_data= mem_to_reg?mem_read_data:alu_result;

pc u_pc(.rst(rst),.clk(clk),.pc_next(pc_next),.pc_out(pc_out));
instruction_memory u_imem(.addr(pc_out),.instruction(instruction));
control_unit u_ctrl(.opcode(instruction[6:0]),.alu_src(alu_src),.mem_to_reg(mem_to_reg),.reg_write(reg_write),.mem_read(mem_read),.mem_write(mem_write),.branch(branch),.alu_op(alu_op)); 
imm_gen u_imm(.instruction(instruction),.imm_out(imm_out));
alu_control u_alu_ctrl(.alu_op(alu_op),.funct3(instruction[14:12]),.funct7(instruction[31:25]),.alu_ctrl(alu_ctrl));
alu u_alu(.a(read_data1),.b(alu_in_b),.alu_ctrl(alu_ctrl),.result(alu_result),.zero(zero));
register_file u_rf(.clk(clk),.rst(rst),.reg_write(reg_write),.rs1(instruction[19:15]),.rs2(instruction[24:20]),.rd(instruction[11:7]),.write_data(wb_data),.read_data1(read_data1),.read_data2(read_data2));
data_memory  u_dmem(.clk(clk),.mem_read(mem_read),.mem_write(mem_write),.addr(alu_result),.write_data(read_data2),.read_data(mem_read_data));

endmodule