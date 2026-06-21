// =============================================================================
// Testbench : tb_ImmediateGeneration
// Description : Verifies sign-extension for all 5 RISC-V immediate formats.
// =============================================================================
`timescale 1ns/1ps

module tb_ImmediateGeneration;

    reg  [31:0] In;
    wire [31:0] Out;

    immediategeneration #(.Width(32)) uut (.In(In), .Out(Out));

    task check;
        input [31:0] exp;
        input [127:0] name;
        begin
            #1;
            if (Out !== exp)
                $display("FAIL [%0s] In=%h | got=%h exp=%h", name, In, Out, exp);
            else
                $display("PASS [%0s] Out=%h", name, Out);
        end
    endtask

    initial begin
        $dumpfile("tb_ImmGen.vcd");
        $dumpvars(0, tb_ImmediateGeneration);

        // I-type: lw x1, 5(x0) -> imm=5  opcode=0000011
        //  Instruction: imm[11:0]=000000000101 rs1=00000 funct3=010 rd=00001
        In = {12'h005, 5'd0, 3'b010, 5'd1, 7'b0000011};
        check(32'd5, "LW_IMM_POS");

        // I-type: lw, negative imm = -3 -> 12'hFFD
        In = {12'hFFD, 5'd1, 3'b010, 5'd2, 7'b0000011};
        check(32'hFFFFFFFD, "LW_IMM_NEG");

        // S-type: sw x2, 8(x1) -> imm=8=0x008  imm[11:5]=0000000 imm[4:0]=01000
        In = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'b01000, 7'b0100011};
        check(32'd8, "SW_IMM");

        // B-type: beq x0, x0, 4  -> offset=4 -> imm encodes 4
        // offset 4: imm[12]=0 imm[11]=0 imm[10:5]=000001 imm[4:1]=0000
        // Instruction bits: [31]=0 [30:25]=000001 [24:20]=00000 [19:15]=00000
        //                   [14:12]=000 [11:8]=0000 [7]=0 [6:0]=1100011
        In = {1'b0, 6'b000001, 5'd0, 5'd0, 3'b000, 4'b0000, 1'b0, 7'b1100011};
        check(32'd4, "BEQ_IMM");

        // JAL: offset +8 -> imm[20|10:1|11|19:12]
        // offset 8: imm[20]=0 imm[10:1]=0000000100 imm[11]=0 imm[19:12]=00000000
        In = {1'b0, 10'b0000000100, 1'b0, 8'b00000000, 5'd5, 7'b1101111};
        check(32'd8, "JAL_IMM");

        // I-type arithmetic: addi x1, x0, -1  -> imm=12'hFFF -> -1
        In = {12'hFFF, 5'd0, 3'b000, 5'd1, 7'b0010011};
        check(32'hFFFFFFFF, "ADDI_NEG1");

        $display("\n=== tb_ImmediateGeneration DONE ===");
        $finish;
    end
endmodule
