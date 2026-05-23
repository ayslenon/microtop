`timescale 1ns/1ns

module tb_rn_16x32b;
    reg clk;
    reg reset;
    reg wr_reg_en;
    reg [3:0] rn_ld;
    reg [31:0] rn_in;

    wire [31:0] r0, r1, r2, r3, r4, r5, r6, r7;
    wire [31:0] r8, r9, r10, r11, r12, r13, r14, r15;

    rn_16x32b uut (
        .clk(clk),
        .reset(reset),
        .wr_reg_en(wr_reg_en),
        .rn_ld(rn_ld),
        .rn_in(rn_in),

        .r0(r0),   .r1(r1),   .r2(r2),   .r3(r3), 
        .r4(r4),   .r5(r5),   .r6(r6),   .r7(r7),
        .r8(r8),   .r9(r9),   .r10(r10), .r11(r11), 
        .r12(r12), .r13(r13), .r14(r14), .r15(r15)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("ondas_rn_16x32b.vcd");
        $dumpvars(0, tb_rn_16x32b);

        $monitor("Time=%0t | wr_reg_en=%b Addr=%d DataIn=0x%h | R0=0x%h | R5=0x%h | R15=0x%h", 
                 $time, wr_reg_en, rn_ld, rn_in, r0, r5, r15);

        reset = 1; wr_reg_en = 0; rn_ld = 0; rn_in = 0;
        #13;
        reset = 0;

        wr_reg_en = 1;
        rn_ld = 4'd0;
        rn_in = 32'hAAAA_1111;
        #10;

        rn_ld = 4'd5;
        rn_in = 32'hBBBB_2222;
        #10;

        rn_ld = 4'd15;
        rn_in = 32'hCCCC_3333;
        #10;

        wr_reg_en = 0;
        rn_ld = 4'd0;
        rn_in = 32'hFFFF_FFFF;
        #10;

        reset = 1;
        #10;
        $finish;
    end

endmodule