// =============================================================================
// Module : instructionmemory
// Description : 512-word ROM-style instruction memory, word-addressed by PC.
//               Pre-loaded with a sample RISC-V RV32I program.
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module instructionmemory #(parameter Width = 32)(
    input  [Width-1:0] address,
    output [Width-1:0] RD
);
    reg [Width-1:0] mem [0:511];

    initial begin : MEM_INIT
        integer i;
        // Clear all
        for (i = 0; i < 512; i = i + 1)
            mem[i] = 32'h00000013; // NOP (addi x0, x0, 0)

        // Sample RV32I program (word-indexed: mem[PC/4])
        // Addr 0x00 : add  x3,  x1, x2    -> mem[0]
        mem[0]  = 32'h002081B3;
        // Addr 0x04 : sub  x5,  x3, x4    -> mem[1]
        mem[1]  = 32'h403202B3;
        // Addr 0x08 : lw   x7,  3(x1)     -> mem[2]
        mem[2]  = 32'h00308383;
        // Addr 0x0C : and  x6,  x1, x1    -> mem[3]
        mem[3]  = 32'h0013F333;
        // Addr 0x10 : sll  x5,  x2, x1    -> mem[4]
        mem[4]  = 32'h001112B3;
        // Addr 0x14 : slt  x5,  x2, x1    -> mem[5]
        mem[5]  = 32'h001122B3;
        // Addr 0x18 : beq  x2,  x2, 4     -> mem[6]
        mem[6]  = 32'h00210463;
        // Addr 0x1C : sltu x5,  x2, x1    -> mem[7]
        mem[7]  = 32'h001132B3;
        // Addr 0x20 : xor  x5,  x2, x1    -> mem[8]
        mem[8]  = 32'h001142B3;
        // Addr 0x24 : srl  x5,  x2, x1    -> mem[9]
        mem[9]  = 32'h001152B3;
        // Addr 0x28 : sra  x5,  x2, x1    -> mem[10]
        mem[10] = 32'h401152B3;
        // Addr 0x2C : jal  x5,  8         -> mem[11]
        mem[11] = 32'h008002EF;
        // Addr 0x30 : addi x5,  x2, 1     -> mem[12]
        mem[12] = 32'h00110293;
        // Addr 0x34 : slti x5,  x2, 3     -> mem[13]
        mem[13] = 32'h00312293;
        // Addr 0x38 : andi x5,  x2, 5     -> mem[14]
        mem[14] = 32'h00517293;
        // Addr 0x3C : slli x5,  x2, 2     -> mem[15]
        mem[15] = 32'h00211293;
        // Addr 0x40 : jalr x5,  x2, 2     -> mem[16]
        mem[16] = 32'h002102E7;
    end

    // Read: word-aligned (divide byte address by 4)
    assign RD = mem[address[31:2]];

endmodule
