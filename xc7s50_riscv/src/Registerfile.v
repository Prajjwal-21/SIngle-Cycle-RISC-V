// =============================================================================
// Module : Registerfile
// Description : 32 x 32-bit RISC-V integer register file.
//               x0 is hardwired to zero.
//               Synchronous write (rising edge), asynchronous read.
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module Registerfile #(parameter Width = 32)(
    input              clk,
    input              RegWrite,
    input  [4:0]       R1,       // read port 1 (rs1)
    input  [4:0]       R2,       // read port 2 (rs2)
    input  [4:0]       W1,       // write address (rd)
    input  [Width-1:0] WD1,      // write data
    output [Width-1:0] RD1,      // read data 1
    output [Width-1:0] RD2       // read data 2
);
    reg [Width-1:0] regs [0:31];

    // Pre-load some registers for simulation visibility
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = {Width{1'b0}};
        regs[0]  = 32'h00000000; // x0 always zero
        regs[1]  = 32'h00000001;
        regs[2]  = 32'h00000002;
        regs[3]  = 32'h00000003;
        regs[4]  = 32'h00000004;
        regs[5]  = 32'h00000005;
        regs[6]  = 32'h00000006;
        regs[7]  = 32'h00000007;
        regs[8]  = 32'h00000008;
        regs[9]  = 32'h00000009;
        regs[10] = 32'h00000010;
    end

    // Synchronous write (x0 is never written)
    always @(posedge clk) begin
        if (RegWrite && W1 != 5'b00000)
            regs[W1] <= WD1;
    end

    // Asynchronous read (x0 always returns 0)
    assign RD1 = (R1 == 5'b00000) ? {Width{1'b0}} : regs[R1];
    assign RD2 = (R2 == 5'b00000) ? {Width{1'b0}} : regs[R2];

endmodule
