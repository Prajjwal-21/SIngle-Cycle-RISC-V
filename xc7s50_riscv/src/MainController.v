// =============================================================================
// Module : mainController
// Description : Single-cycle RISC-V main control unit.
//               Decodes 7-bit opcode and asserts datapath control signals.
//
//   Signal      | R-type | lw    | sw    | beq   | I-type | jalr  | jal
//   ------------|--------|-------|-------|-------|--------|-------|------
//   ALUSrc      |   0    |   1   |   1   |   0   |   1    |   1   |   1
//   MemtoReg[1] |   0    |   0   |   0   |   0   |   0    |   0   |   1  (PC+4)
//   MemtoReg[0] |   0    |   1   |   0   |   0   |   0    |   0   |   0  (Mem)
//   RegWrite    |   1    |   1   |   0   |   0   |   1    |   1   |   1
//   MemRead     |   0    |   1   |   0   |   0   |   0    |   0   |   0
//   MemWrite    |   0    |   0   |   1   |   0   |   0    |   0   |   0
//   Branch      |   0    |   0   |   0   |   1   |   0    |   0   |   0
//   jump        |   0    |   0   |   0   |   0   |   0    |   1   |   1
//   Asel        |   0    |   0   |   0   |   0   |   0    |   0   |   1  (PC as ALU A)
//   ALUOp[1:0]  |  10    |  00   |  00   |  01   |  11    |  11   |  xx
//
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module mainController (
    input  [6:0] Opcode,
    output       ALUSrc,
    output [1:0] MemtoReg,
    output       RegWrite,
    output       MemRead,
    output       MemWrite,
    output       Branch,
    output       jump,
    output       Asel,
    output [1:0] Aluop
);
    // {ALUSrc, MemtoReg[1:0], RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop[1:0]}
    reg [10:0] control;

    assign {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = control;

    always @(*) begin
        case (Opcode)
            7'b0110011 : control = 11'b0_00_1_0_0_0_0_0_10; // R-type
            7'b0000011 : control = 11'b1_01_1_1_0_0_0_0_00; // lw
            7'b0100011 : control = 11'b1_00_0_0_1_0_0_0_00; // sw
            7'b1100011 : control = 11'b0_00_0_0_0_1_0_0_01; // beq
            7'b0010011 : control = 11'b1_00_1_0_0_0_0_0_11; // I-type (addi etc.)
            7'b1100111 : control = 11'b1_10_1_0_0_0_1_0_11; // jalr
            7'b1101111 : control = 11'b0_10_1_0_0_0_1_1_00; // jal
            default    : control = 11'b0_00_0_0_0_0_0_0_00;
        endcase
    end

endmodule
