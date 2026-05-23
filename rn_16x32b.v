module rn_16x32b (
    input wire clk,
    input wire reset,
    input wire wr_reg_en,
    input wire [3:0] rn_ld,
    input wire [31:0] rn_in,
    
    output wire [31:0] r0, r1, r2, r3, r4, r5, r6, r7,
    output wire [31:0] r8, r9, r10, r11, r12, r13, r14, r15
);

    wire [31:0] reg_out [15:0];    
    wire [15:0] load_enable;

    assign load_enable = (wr_reg_en) ? (16'b1 << rn_ld) : 16'b0;

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : gen_banco
            reg_n #(.N(32)) reg_inst (
                .clk(clk),
                .reset(reset),
                .load(load_enable[i]),
                .d(rn_in),
                .q(reg_out[i])
            );
        end
    endgenerate

    assign r0  = reg_out[0];
    assign r1  = reg_out[1];
    assign r2  = reg_out[2];
    assign r3  = reg_out[3];
    assign r4  = reg_out[4];
    assign r5  = reg_out[5];
    assign r6  = reg_out[6];
    assign r7  = reg_out[7];
    assign r8  = reg_out[8];
    assign r9  = reg_out[9];
    assign r10 = reg_out[10];
    assign r11 = reg_out[11];
    assign r12 = reg_out[12];
    assign r13 = reg_out[13];
    assign r14 = reg_out[14];
    assign r15 = reg_out[15];

endmodule