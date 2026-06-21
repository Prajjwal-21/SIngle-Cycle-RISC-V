// =============================================================================
// Module : architecture  (Single-Cycle RISC-V RV32I Datapath)
// Description : Connects all datapath components into a complete single-cycle
//               RISC-V processor.  All paths are 32-bit.
//
//  Datapath summary
//  ────────────────
//  PC  ──► InstructionMemory ──► Decode ──► RegisterFile
//                                       ──► ImmGen
//                                       ──► MainController
//                                       ──► ALUControl
//
//  [A-mux]  PC  /  RD1   ──►┐
//                             ├──► ALU ──► DataMemory / WB-mux ──► RegFile.WD
//  [B-mux]  RD2 / Imm   ──►┘
//
//  PC-next = branch target / JAL target / JALR target / PC+4
//
// Fixes vs. original architecture.v:
//   1. All wires unified to 32-bit (no 64-bit mixing)
//   2. PCCounter now has synchronous reset (rst input)
//   3. mainController now drives Asel
//   4. InstructionMemory / DataMemory use word-aligned addressing
//   5. All undeclared wires explicitly declared
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
`timescale 1ns/1ps

module architecture (
    input clk,
    input rst
);
    // ── Wire declarations ─────────────────────────────────────────────────────
    wire [31:0] PC, PC_next, PCPlus4;
    wire [31:0] RD;                         // instruction word
    wire [31:0] RD1, RD2;                   // register read data
    wire [31:0] Imm;                         // sign-extended immediate
    wire [31:0] ALU_A, ALU_B;               // ALU operands
    wire [31:0] ALUOut;                      // ALU result
    wire [31:0] DataOut;                     // data memory read data
    wire [31:0] WriteData;                   // register file write-back data
    wire [31:0] BranchTarget;               // PC + (imm << 1)
    wire [31:0] ImmShifted;                 // imm << 1
    wire [31:0] PCaddress;                  // PC+4  or  BranchTarget
    wire [31:0] JumpTarget;                 // jalr: ALUOut  or  jal: handled via ALU

    // ── Control signals ───────────────────────────────────────────────────────
    wire        ALUSrc, RegWrite, MemRead, MemWrite, Branch, jump, Asel;
    wire [1:0]  MemtoReg, Aluop;
    wire [3:0]  Control;                    // ALU control
    wire        Zero;                       // ALU zero flag
    wire        BranchTaken;               // Branch & Zero

    // ── PC Logic ─────────────────────────────────────────────────────────────
    // Branch target: PC + (imm << 1)
    shift       SH1 (.In(Imm),          .out(ImmShifted));
    add         BA  (.A1(PC),           .A2(ImmShifted), .Y(BranchTarget));

    // PC+4
    adder       A1  (.PC(PC),           .PCPlus4(PCPlus4));

    // Branch mux: select PC+4 or branch target
    assign BranchTaken = Branch & Zero;
    MUX #(32)   M_Branch (.a(PCPlus4),  .b(BranchTarget), .s(BranchTaken), .out(PCaddress));

    // Jump mux: select branch/PC+4 result or jump target (ALU result = PC+imm for JAL / rs1+imm for JALR)
    MUX #(32)   M_Jump   (.a(PCaddress),.b(ALUOut),        .s(jump),        .out(PC_next));

    // PC register
    PCCounter   PC1 (.clk(clk), .rst(rst), .PC_next(PC_next), .PC(PC));

    // ── Instruction Fetch ────────────────────────────────────────────────────
    instructionmemory  IM1 (.address(PC),      .RD(RD));

    // ── Decode / Control ─────────────────────────────────────────────────────
    mainController  MC1 (
        .Opcode   (RD[6:0]),
        .ALUSrc   (ALUSrc),
        .MemtoReg (MemtoReg),
        .RegWrite (RegWrite),
        .MemRead  (MemRead),
        .MemWrite (MemWrite),
        .Branch   (Branch),
        .jump     (jump),
        .Asel     (Asel),
        .Aluop    (Aluop)
    );

    // ── Register File ────────────────────────────────────────────────────────
    Registerfile RF1 (
        .clk     (clk),
        .RegWrite(RegWrite),
        .R1      (RD[19:15]),   // rs1
        .R2      (RD[24:20]),   // rs2
        .W1      (RD[11:7]),    // rd
        .WD1     (WriteData),
        .RD1     (RD1),
        .RD2     (RD2)
    );

    // ── Immediate Generation ─────────────────────────────────────────────────
    immediategeneration IG1 (.In(RD), .Out(Imm));

    // ── ALU ──────────────────────────────────────────────────────────────────
    // A-operand mux: RD1 (register) or PC (for JAL)
    MUX #(32)   M_Asel (.a(RD1), .b(PC), .s(Asel), .out(ALU_A));

    // B-operand mux: RD2 (register) or sign-extended immediate
    MUX #(32)   M_ALUSrc (.a(RD2), .b(Imm), .s(ALUSrc), .out(ALU_B));

    ALUControl  AC1 (
        .Aluop  (Aluop),
        .funct7 (RD[30]),
        .funct3 (RD[14:12]),
        .Control(Control)
    );

    ALU #(32)   ALU1 (
        .controlsignal(Control),
        .A1           (ALU_A),
        .A2           (ALU_B),
        .Y            (ALUOut),
        .zero         (Zero)
    );

    // ── Data Memory ──────────────────────────────────────────────────────────
    DataMemory  DM1 (
        .clk      (clk),
        .MemWrite (MemWrite),
        .MemRead  (MemRead),
        .address  (ALUOut),
        .WriteData(RD2),
        .ReadData (DataOut)
    );

    // ── Write-Back Mux (3-to-1) ──────────────────────────────────────────────
    // MemtoReg 00 -> ALUOut
    // MemtoReg 01 -> DataOut  (lw)
    // MemtoReg 10 -> PCPlus4  (jal/jalr link register)
    MUX1 #(32)  WB_MUX (
        .a  (ALUOut),
        .b  (DataOut),
        .c  (PCPlus4),
        .s  (MemtoReg),
        .out(WriteData)
    );

endmodule
