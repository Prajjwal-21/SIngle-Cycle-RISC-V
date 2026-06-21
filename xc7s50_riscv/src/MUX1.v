// =============================================================================
// Module : MUX1
// Description : 3-to-1 multiplexer (parameterized width) for WB stage
//               s=00 -> a (ALU result)
//               s=01 -> b (Data Memory)
//               s=10 -> c (PC+4 for JAL/JALR link)
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module MUX1 #(parameter Width = 32)(
    input  [Width-1:0] a,
    input  [Width-1:0] b,
    input  [Width-1:0] c,
    input  [1:0]       s,
    output [Width-1:0] out
);
    assign out = (s == 2'b10) ? c :
                 (s == 2'b01) ? b : a;
endmodule
