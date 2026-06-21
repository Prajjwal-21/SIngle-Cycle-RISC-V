// =============================================================================
// Testbench : tb_ALU
// Description : Exhaustively tests all 10 ALU operations with representative
//               operand pairs. Checks Y and Zero outputs.
// Simulator  : Vivado xsim / ModelSim / Icarus Verilog
// =============================================================================
`timescale 1ns/1ps

module tb_ALU;

    reg  [3:0]  controlsignal;
    reg  [31:0] A1, A2;
    wire [31:0] Y;
    wire        zero;

    // Instantiate DUT
    ALU #(.Width(32)) uut (
        .controlsignal(controlsignal),
        .A1(A1), .A2(A2),
        .Y(Y),   .zero(zero)
    );

    // Task for checking results
    task check;
        input [63:0] expected_Y;
        input        expected_zero;
        input [127:0] test_name;
        begin
            #5;
            if (Y !== expected_Y[31:0] || zero !== expected_zero) begin
                $display("FAIL [%0s] ctrl=%b A1=%0d A2=%0d | got Y=%0d zero=%b | exp Y=%0d zero=%b",
                         test_name, controlsignal, A1, A2, Y, zero,
                         expected_Y[31:0], expected_zero);
            end else begin
                $display("PASS [%0s] Y=%0d zero=%b", test_name, Y, zero);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_ALU.vcd");
        $dumpvars(0, tb_ALU);

        // AND
        controlsignal = 4'b0000; A1 = 32'hFF00FF00; A2 = 32'h0F0F0F0F; #1;
        check(32'h0F000F00, 1'b0, "AND");

        // OR
        controlsignal = 4'b0001; A1 = 32'hFF000000; A2 = 32'h000000FF; #1;
        check(32'hFF0000FF, 1'b0, "OR");

        // ADD
        controlsignal = 4'b0010; A1 = 32'd10; A2 = 32'd20; #1;
        check(32'd30, 1'b0, "ADD");

        // ADD producing zero
        controlsignal = 4'b0010; A1 = 32'd0; A2 = 32'd0; #1;
        check(32'd0, 1'b1, "ADD_ZERO");

        // SUB
        controlsignal = 4'b0110; A1 = 32'd50; A2 = 32'd50; #1;
        check(32'd0, 1'b1, "SUB_ZERO");

        controlsignal = 4'b0110; A1 = 32'd100; A2 = 32'd40; #1;
        check(32'd60, 1'b0, "SUB");

        // SLL
        controlsignal = 4'b0011; A1 = 32'd1; A2 = 32'd3; #1;
        check(32'd8, 1'b0, "SLL");

        // SLT (signed)  -> 5 < 10 = 1 (true)
        controlsignal = 4'b0100; A1 = 32'd5; A2 = 32'd10; #1;
        check(32'd1, 1'b0, "SLT_TRUE");

        controlsignal = 4'b0100; A1 = 32'd10; A2 = 32'd5; #1;
        check(32'd0, 1'b1, "SLT_FALSE");

        // negative signed: -1 < 1
        controlsignal = 4'b0100; A1 = 32'hFFFFFFFF; A2 = 32'd1; #1;
        check(32'd1, 1'b0, "SLT_NEG");

        // SLTU (unsigned)
        controlsignal = 4'b0101; A1 = 32'd5; A2 = 32'd10; #1;
        check(32'd1, 1'b0, "SLTU_TRUE");

        // XOR
        controlsignal = 4'b0111; A1 = 32'hAAAAAAAA; A2 = 32'h55555555; #1;
        check(32'hFFFFFFFF, 1'b0, "XOR");

        // SRL
        controlsignal = 4'b1000; A1 = 32'd256; A2 = 32'd4; #1;
        check(32'd16, 1'b0, "SRL");

        // SRA (arithmetic: sign bit preserved)
        controlsignal = 4'b1010; A1 = 32'h80000000; A2 = 32'd1; #1;
        check(32'hC0000000, 1'b0, "SRA");

        $display("\n=== tb_ALU DONE ===");
        $finish;
    end
endmodule
