// =============================================================================
// Module : adder
// Description : Dedicated PC+4 incrementer
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module adder #(parameter Width = 32)(
    input  [Width-1:0] PC,
    output [Width-1:0] PCPlus4
);
    assign PCPlus4 = PC + 32'd4;
endmodule
