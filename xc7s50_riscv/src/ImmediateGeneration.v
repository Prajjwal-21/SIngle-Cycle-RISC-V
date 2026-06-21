// =============================================================================
// Module : immediategeneration
// Description : Sign-extends immediate field for all RISC-V RV32I instruction
//               formats (I, S, B, J, JALR)
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module immediategeneration #(parameter Width = 32)(
    input  [Width-1:0]     In,
    output reg [Width-1:0] Out
);
    wire [6:0] opcode = In[6:0];

    always @(*) begin
        case (opcode)
            // I-type: lw
            7'b0000011 : Out = {{20{In[31]}}, In[31:20]};
            // S-type: sw
            7'b0100011 : Out = {{20{In[31]}}, In[31:25], In[11:7]};
            // B-type: beq, bne...
            7'b1100011 : Out = {{19{In[31]}}, In[31], In[7], In[30:25], In[11:8], 1'b0};
            // I-type arithmetic (addi, ori, etc.)
            7'b0010011 : Out = {{20{In[31]}}, In[31:20]};
            // JALR
            7'b1100111 : Out = {{20{In[31]}}, In[31:20]};
            // JAL  (J-type)
            7'b1101111 : Out = {{11{In[31]}}, In[31], In[19:12], In[20], In[30:21], 1'b0};
            default    : Out = {Width{1'b0}};
        endcase
    end

endmodule
