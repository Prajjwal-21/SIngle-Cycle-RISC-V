// =============================================================================
// Testbench : tb_DataMemory
// Description : Tests synchronous write and asynchronous read, word-alignment,
//               and MemRead/MemWrite enable gating.
// =============================================================================
`timescale 1ns/1ps

module tb_DataMemory;

    reg         clk = 0;
    reg         MemWrite, MemRead;
    reg  [31:0] address, WriteData;
    wire [31:0] ReadData;

    DataMemory #(.Width(32)) uut (
        .clk      (clk),
        .MemWrite (MemWrite),
        .MemRead  (MemRead),
        .address  (address),
        .WriteData(WriteData),
        .ReadData (ReadData)
    );

    always #5 clk = ~clk;  // 100 MHz

    task check_read;
        input [31:0] exp;
        input [127:0] name;
        begin
            if (ReadData !== exp)
                $display("FAIL [%0s] addr=%0d | got=%h exp=%h", name, address, ReadData, exp);
            else
                $display("PASS [%0s] ReadData=%h", name, ReadData);
        end
    endtask

    initial begin
        $dumpfile("tb_DataMemory.vcd");
        $dumpvars(0, tb_DataMemory);

        // ── Read pre-loaded values ─────────────────────────────────────────
        MemWrite=0; MemRead=1;
        address=32'd0; #2; check_read(32'h00000000, "PRE_ADDR0");
        address=32'd4; #2; check_read(32'h00000001, "PRE_ADDR4");
        address=32'd8; #2; check_read(32'h00000002, "PRE_ADDR8");

        // ── Write 0xCAFEBABE to address 32 (word index 8) ─────────────────
        MemRead=0; MemWrite=1;
        address=32'd32; WriteData=32'hCAFEBABE;
        @(posedge clk); #1;     // write on rising edge

        // ── Read it back ──────────────────────────────────────────────────
        MemWrite=0; MemRead=1;
        address=32'd32; #2;
        check_read(32'hCAFEBABE, "WRITE_READBACK");

        // ── Disabled read returns 0 ────────────────────────────────────────
        MemRead=0; address=32'd32; #2;
        if (ReadData !== 32'h00000000)
            $display("FAIL [MEMREAD_DISABLE] got=%h", ReadData);
        else
            $display("PASS [MEMREAD_DISABLE] ReadData=0 when MemRead=0");

        $display("\n=== tb_DataMemory DONE ===");
        $finish;
    end
endmodule
