// =============================================================================
// Testbench : tb_architecture  (System-Level / Integration Test)
// Description : Runs the full single-cycle RISC-V processor for N clock cycles
//               and dumps waveforms. Monitors PC, instruction, key register
//               write-backs, and ALU result after each cycle.
//
//   The instruction memory is pre-loaded with the following program:
//
//   Addr | Hex        | Assembly              | Expected result
//   ─────|────────────|───────────────────────|──────────────────────────────
//   0x00 | 002081B3   | add  x3, x1, x2      | x3  = 1 + 2 = 3
//   0x04 | 403202B3   | sub  x5, x4, x3     (was x4-x3) x5 = 4 - 3 = 1
//   0x08 | 00308383   | lw   x7, 3(x1)       | x7  = mem[1+3]=mem[4]= 4
//   0x0C | 0013F333   | and  x6, x7, x1      | x6  = 4 & 1 = 0
//   0x10 | 001112B3   | sll  x5, x2, x1      | x5  = 2 << 1 = 4
//   0x14 | 001122B3   | slt  x5, x2, x1      | x5  = (2<1)?1:0 = 0
//   0x18 | 00210463   | beq  x2, x2, +8      | branch to 0x24 (skip 2)
//   ...  | (skipped)  |                       |
//   0x24 | 001142B3   | xor  x5, x2, x1      | x5  = 2^1 = 3
//   0x28 | 401152B3   | sra  x5, x2, x1      | x5  = 2 >>> 1 = 1
//   0x2C | 008002EF   | jal  x5, +8          | jump to 0x34, x5=0x30
//   0x34 | 00312293   | slti x5, x2, 3       | x5  = (2<3)?1:0 = 1
//   0x38 | 00517293   | andi x5, x2, 5       | x5  = 2 & 5 = 0
//   0x3C | 00211293   | slli x5, x2, 2       | x5  = 2 << 2 = 8
//   0x40 | 002102E7   | jalr x5, x2, 2       | jump to x2+2=4, x5=0x44
//
// Simulation runs for 30 clock cycles.
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
`timescale 1ns/1ps

module tb_architecture;

    reg clk = 0;
    reg rst;

    // DUT
    architecture DUT (
        .clk(clk),
        .rst(rst)
    );

    // 100 MHz sim clock
    always #5 clk = ~clk;

    // ── Monitor helper ────────────────────────────────────────────────────────
    integer cycle = 0;

    always @(posedge clk) begin
        #1; // let signals settle
        cycle = cycle + 1;
        $display("Cycle %02d | PC=0x%04h | Instr=0x%08h | ALUOut=0x%08h | WrReg=x%02d WrData=0x%08h | Zero=%b",
                 cycle,
                 DUT.PC,
                 DUT.RD,
                 DUT.ALUOut,
                 DUT.RD[11:7],      // rd field
                 DUT.WriteData,
                 DUT.Zero
        );
    end

    initial begin
        $dumpfile("tb_architecture.vcd");
        $dumpvars(0, tb_architecture);

        // ── Reset for 2 cycles ───────────────────────────────────────────────
        rst = 1;
        repeat(2) @(posedge clk);
        rst = 0;
        $display("\n--- Reset released, starting program ---\n");
        $display("%-6s | %-6s | %-10s | %-10s | %-14s | %s",
                 "Cycle", "PC", "Instr", "ALUOut", "WrReg/WrData", "Zero");
        $display("%s", {80{"-"}});

        // ── Run 30 cycles ────────────────────────────────────────────────────
        repeat(30) @(posedge clk);

        // ── Final register file snapshot ─────────────────────────────────────
        $display("\n--- Register File Snapshot ---");
        $display("x1 = %0d", DUT.RF1.regs[1]);
        $display("x2 = %0d", DUT.RF1.regs[2]);
        $display("x3 = %0d", DUT.RF1.regs[3]);
        $display("x4 = %0d", DUT.RF1.regs[4]);
        $display("x5 = %0d", DUT.RF1.regs[5]);
        $display("x6 = %0d", DUT.RF1.regs[6]);
        $display("x7 = %0d", DUT.RF1.regs[7]);

        $display("\n--- Data Memory Snapshot (first 8 words) ---");
        $display("mem[0]=0x%h mem[1]=0x%h mem[2]=0x%h mem[3]=0x%h",
                 DUT.DM1.mem[0], DUT.DM1.mem[1],
                 DUT.DM1.mem[2], DUT.DM1.mem[3]);
        $display("mem[4]=0x%h mem[5]=0x%h mem[6]=0x%h mem[7]=0x%h",
                 DUT.DM1.mem[4], DUT.DM1.mem[5],
                 DUT.DM1.mem[6], DUT.DM1.mem[7]);

        $display("\n=== tb_architecture DONE ===");
        $finish;
    end

    // ── Timeout watchdog ──────────────────────────────────────────────────────
    initial begin
        #10000;
        $display("TIMEOUT - simulation killed");
        $finish;
    end

endmodule
