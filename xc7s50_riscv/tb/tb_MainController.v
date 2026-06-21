// =============================================================================
// Testbench : tb_MainController
// Description : Applies every supported opcode and checks all 9 control outputs.
// =============================================================================
`timescale 1ns/1ps

module tb_MainController;

    reg  [6:0] Opcode;
    wire       ALUSrc, RegWrite, MemRead, MemWrite, Branch, jump, Asel;
    wire [1:0] MemtoReg, Aluop;

    mainController uut (
        .Opcode  (Opcode),
        .ALUSrc  (ALUSrc),
        .MemtoReg(MemtoReg),
        .RegWrite(RegWrite),
        .MemRead (MemRead),
        .MemWrite(MemWrite),
        .Branch  (Branch),
        .jump    (jump),
        .Asel    (Asel),
        .Aluop   (Aluop)
    );

    task display_ctrl;
        input [6:0] op;
        input [63:0] name;
        begin
            Opcode = op; #2;
            $display("%-8s | ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b jump=%b Asel=%b Aluop=%b",
                     name, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop);
        end
    endtask

    initial begin
        $dumpfile("tb_MainController.vcd");
        $dumpvars(0, tb_MainController);

        $display("Opcode   | ALUSrc MemtoReg RegWrite MemRead MemWrite Branch jump Asel Aluop");
        $display("---------|-----------------------------------------------------------------------");

        display_ctrl(7'b0110011, "R-type ");
        display_ctrl(7'b0000011, "lw     ");
        display_ctrl(7'b0100011, "sw     ");
        display_ctrl(7'b1100011, "beq    ");
        display_ctrl(7'b0010011, "I-type ");
        display_ctrl(7'b1100111, "jalr   ");
        display_ctrl(7'b1101111, "jal    ");

        $display("\n=== tb_MainController DONE ===");
        $finish;
    end
endmodule
