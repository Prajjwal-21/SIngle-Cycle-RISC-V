// =============================================================================
// Module : shift
// Description : Left-shifts the sign-extended immediate by 1 bit.
//               Used to convert the B-type / J-type immediate to a byte offset.
//               NOTE: The immediate generator already appends a 0 LSB for
//               B/J types, so this module provides an additional *1 shift
//               for legacy compatibility with the original design.
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module shift #(parameter Width = 32)(
    input  [Width-1:0] In,
    output [Width-1:0] out
);
    assign out = In << 1;
endmodule
