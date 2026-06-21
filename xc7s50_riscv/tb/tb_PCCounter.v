// =============================================================================
// Testbench : tb_PCCounter
// Description : Tests synchronous reset, and normal PC update on rising edge.
// =============================================================================
`timescale 1ns/1ps

module tb_PCCounter;

    reg        clk = 0;
    reg        rst;
    reg [31:0] PC_next;
    wire[31:0] PC;

    PCCounter #(.Width(32)) uut (
        .clk    (clk),
        .rst    (rst),
        .PC_next(PC_next),
        .PC     (PC)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_PCCounter.vcd");
        $dumpvars(0, tb_PCCounter);

        // Reset
        rst=1; PC_next=32'hDEAD; @(posedge clk); #1;
        $display("After RST PC=%h (expect 0)", PC);

        // Load PC = 4
        rst=0; PC_next=32'd4; @(posedge clk); #1;
        $display("PC after load 4 = %0d (expect 4)", PC);

        // Load PC = 8
        PC_next=32'd8; @(posedge clk); #1;
        $display("PC after load 8 = %0d (expect 8)", PC);

        // Assert reset mid-flight
        rst=1; PC_next=32'hFFFFFFFF; @(posedge clk); #1;
        $display("PC after mid-flight RST = %0d (expect 0)", PC);

        $display("\n=== tb_PCCounter DONE ===");
        $finish;
    end
endmodule
