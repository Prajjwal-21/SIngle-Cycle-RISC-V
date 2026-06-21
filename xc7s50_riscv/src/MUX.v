// =============================================================================
// Module : MUX
// Description : 2-to-1 multiplexer (parameterized width)
//               s=0 -> a,  s=1 -> b
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module MUX #(parameter Width = 32)(
    input  [Width-1:0] a,
    input  [Width-1:0] b,
    input              s,
    output [Width-1:0] out
);
    assign out = s ? b : a;
endmodule
