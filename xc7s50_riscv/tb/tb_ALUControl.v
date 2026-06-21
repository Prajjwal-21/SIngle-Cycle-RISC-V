// =============================================================================
// Testbench : tb_ALUControl
// Description : Verifies all ALUControl decode paths:
//               ALUOp=00 (ADD), ALUOp=01 (SUB),
//               ALUOp=10 (R-type), ALUOp=11 (I-type)
// =============================================================================
`timescale 1ns/1ps

module tb_ALUControl;

    reg  [1:0] Aluop;
    reg        funct7;
    reg  [2:0] funct3;
    wire [3:0] Control;

    ALUControl uut (
        .Aluop(Aluop), .funct7(funct7), .funct3(funct3),
        .Control(Control)
    );

    task check;
        input [3:0] exp;
        input [127:0] name;
        begin
            #1;
            if (Control !== exp)
                $display("FAIL [%0s] op=%b f7=%b f3=%b | got=%b exp=%b",
                         name, Aluop, funct7, funct3, Control, exp);
            else
                $display("PASS [%0s] Control=%b", name, Control);
        end
    endtask

    initial begin
        $dumpfile("tb_ALUControl.vcd");
        $dumpvars(0, tb_ALUControl);

        // --- lw/sw: always ADD ---
        Aluop=2'b00; funct7=0; funct3=3'b000; check(4'b0010, "LW_ADD");

        // --- branch: always SUB ---
        Aluop=2'b01; funct7=0; funct3=3'b000; check(4'b0110, "BEQ_SUB");

        // --- R-type ---
        Aluop=2'b10;
        funct7=0; funct3=3'b000; check(4'b0010, "R_ADD");
        funct7=1; funct3=3'b000; check(4'b0110, "R_SUB");
        funct7=0; funct3=3'b111; check(4'b0000, "R_AND");
        funct7=0; funct3=3'b110; check(4'b0001, "R_OR");
        funct7=0; funct3=3'b001; check(4'b0011, "R_SLL");
        funct7=0; funct3=3'b010; check(4'b0100, "R_SLT");
        funct7=0; funct3=3'b011; check(4'b0101, "R_SLTU");
        funct7=0; funct3=3'b100; check(4'b0111, "R_XOR");
        funct7=0; funct3=3'b101; check(4'b1000, "R_SRL");
        funct7=1; funct3=3'b101; check(4'b1010, "R_SRA");

        // --- I-type ---
        Aluop=2'b11;
        funct7=0; funct3=3'b000; check(4'b0010, "I_ADDI");
        funct7=0; funct3=3'b010; check(4'b0100, "I_SLTI");
        funct7=0; funct3=3'b011; check(4'b0101, "I_SLTIU");
        funct7=0; funct3=3'b100; check(4'b0111, "I_XORI");
        funct7=0; funct3=3'b110; check(4'b0001, "I_ORI");
        funct7=0; funct3=3'b111; check(4'b0000, "I_ANDI");
        funct7=0; funct3=3'b001; check(4'b0011, "I_SLLI");
        funct7=0; funct3=3'b101; check(4'b1000, "I_SRLI");
        funct7=1; funct3=3'b101; check(4'b1010, "I_SRAI");

        $display("\n=== tb_ALUControl DONE ===");
        $finish;
    end
endmodule
