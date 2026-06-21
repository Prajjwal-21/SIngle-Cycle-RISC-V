// =============================================================================
// Module : add
// Description : Generic 32-bit adder used for branch target calculation
//               (PC + sign-extended immediate << 1)
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module add #(parameter Width = 32)(
    input  [Width-1:0] A1,
    input  [Width-1:0] A2,
    output [Width-1:0] Y
);
    assign Y = A1 + A2;
endmodule
