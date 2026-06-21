// =============================================================================
// Module : ALUControl
// Description : Generates 4-bit ALU control signal from ALUOp and funct fields
//               ALUOp 00 -> ADD (load/store)
//               ALUOp 01 -> SUB (branch)
//               ALUOp 10 -> R-type  (use funct7/funct3)
//               ALUOp 11 -> I-type  (use funct3 only, funct7 ignored except srai)
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module ALUControl (
    input  [1:0] Aluop,
    input        funct7,
    input  [2:0] funct3,
    output reg [3:0] Control
);

    always @(*) begin
        case (Aluop)
            2'b00 : Control = 4'b0010;  // ADD  (lw / sw)
            2'b01 : Control = 4'b0110;  // SUB  (beq)
            2'b10 : begin               // R-type
                case ({funct7, funct3})
                    4'b0000 : Control = 4'b0010; // add
                    4'b1000 : Control = 4'b0110; // sub
                    4'b0111 : Control = 4'b0000; // and
                    4'b0110 : Control = 4'b0001; // or
                    4'b0001 : Control = 4'b0011; // sll
                    4'b0010 : Control = 4'b0100; // slt
                    4'b0011 : Control = 4'b0101; // sltu
                    4'b0100 : Control = 4'b0111; // xor
                    4'b0101 : Control = 4'b1000; // srl
                    4'b1101 : Control = 4'b1010; // sra
                    default : Control = 4'b0000;
                endcase
            end
            2'b11 : begin               // I-type (addi, slti, etc.)
                case ({funct7, funct3})
                    4'b0000 : Control = 4'b0010; // addi
                    4'b0010 : Control = 4'b0100; // slti
                    4'b0011 : Control = 4'b0101; // sltiu
                    4'b0100 : Control = 4'b0111; // xori
                    4'b0110 : Control = 4'b0001; // ori
                    4'b0111 : Control = 4'b0000; // andi
                    4'b0001 : Control = 4'b0011; // slli
                    4'b0101 : Control = 4'b1000; // srli
                    4'b1101 : Control = 4'b1010; // srai
                    default : Control = 4'b0000;
                endcase
            end
            default : Control = 4'b0000;
        endcase
    end

endmodule
