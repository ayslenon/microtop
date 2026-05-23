module microtop(clk, reset);
input clk, reset;

wire wren;

wire [31:0] data_prog, data_in, data_out, address_data;

wire [15:0] address_prog;

wire [3:0] sel_op_alu;
wire sel_a_alu, sel_reg_a_alu;
wire [1:0] sel_b_alu, sel_source;
wire sel_ret_r15;
wire [1:0] sel_pc;
wire pc_ld, ir_ld, wr_reg_en;
wire [3:0] rn_ld;

wire [5:0] op;
wire [4:0] rs, rt, rd;
wire a_eq_b;

memprog	memprog_inst (
	.address ( address_prog ),
	.clock ( ~clk ),
	.q ( data_prog )
	);

memdata	memdata_inst (
	.address ( address_data[15:0] ),
	.clock ( clk ),
	.data ( data_out ),
	.wren ( wren ),
	.q ( data_in )
	);
	
microprocessador uP_inst (
   .clk (clk), .reset (reset),
	 .op (op), .rs (rs), .rt (rt), .rd (rd),
	 .a_eq_b (a_eq_b),
	 .wr_en (wren), .sel_op_alu (sel_op_alu),
	 .sel_a_alu (sel_a_alu), .sel_b_alu (sel_b_alu), .sel_reg_a_alu (sel_reg_a_alu),
	 .sel_source (sel_source), .sel_pc (sel_pc),
	 .sel_ret_r15 (sel_ret_r15), .pc_ld (pc_ld), .ir_ld (ir_ld), .wr_reg_en (wr_reg_en), .rn_ld (rn_ld)
);

datapath datapath_inst (
	.clk (clk), .reset (reset),
	.data_in (data_in), .data_prog (data_prog),
	.sel_op_alu (sel_op_alu), .sel_a_alu (sel_a_alu),
	.sel_reg_a_alu (sel_reg_a_alu), .sel_b_alu (sel_b_alu),
	.sel_source (sel_source),
	.sel_ret_r15 (sel_ret_r15), .sel_pc (sel_pc),
	.pc_ld (pc_ld), .ir_ld (ir_ld), .wr_reg_en (wr_reg_en), .rn_ld (rn_ld),
	.op (op), .rs (rs), .rt (rt), .rd (rd), .a_eq_b (a_eq_b),
	.data_out (data_out), .address_data (address_data), .address_prog (address_prog)
);


endmodule