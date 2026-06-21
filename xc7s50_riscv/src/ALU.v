// =============================================================================
// Module : ALU
// Description : 32-bit Arithmetic Logic Unit for RISC-V RV32I
// Supported ops: AND, OR, ADD, SUB, SLL, SLT (signed), SLTU (unsigned),
//                XOR, SRL, SRA
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module ALU #(parameter Width = 32)(
    input  [3:0]       controlsignal,
    input  [Width-1:0] A1, A2,
    output reg [Width-1:0] Y,
    output             zero
);

    always @(*) begin
        case (controlsignal)
            4'b0000 : Y = A1 & A2;                                    // AND
            4'b0001 : Y = A1 | A2;                                    // OR
            4'b0010 : Y = A1 + A2;                                    // ADD
            4'b0110 : Y = A1 - A2;                                    // SUB
            4'b0011 : Y = A1 << A2[4:0];                              // SLL
            4'b0100 : Y = ($signed(A1) < $signed(A2)) ? 32'd1 : 32'd0; // SLT (signed)
            4'b0101 : Y = (A1 < A2) ? 32'd1 : 32'd0;                 // SLTU (unsigned)
            4'b0111 : Y = A1 ^ A2;                                    // XOR
            4'b1000 : Y = A1 >> A2[4:0];                              // SRL
            4'b1010 : Y = $signed(A1) >>> A2[4:0];                    // SRA
            default : Y = {Width{1'b0}};
        endcase
    end

    assign zero = (Y == {Width{1'b0}}) ? 1'b1 : 1'b0;

endmodule
