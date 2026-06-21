// =============================================================================
// Module : PCCounter
// Description : Program Counter register – loads next PC on rising clock edge.
//               Held at 0 while rst is asserted (active-high synchronous reset).
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module PCCounter #(parameter Width = 32)(
    input              clk,
    input              rst,      // active-high synchronous reset
    input  [Width-1:0] PC_next,
    output reg [Width-1:0] PC
);
    always @(posedge clk) begin
        if (rst)
            PC <= {Width{1'b0}};
        else
            PC <= PC_next;
    end
endmodule
