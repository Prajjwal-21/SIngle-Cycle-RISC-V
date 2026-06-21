// =============================================================================
// Module : DataMemory
// Description : 512-word byte-addressed data memory (word-aligned accesses)
//               Synchronous write, asynchronous read
// Target Device: xc7s50 (Spartan-7)
// =============================================================================
module DataMemory #(parameter Width = 32)(
    input              clk,
    input              MemWrite,
    input              MemRead,
    input  [Width-1:0] address,
    input  [Width-1:0] WriteData,
    output reg [Width-1:0] ReadData
);
    // 512 words of 32-bit data memory
    reg [Width-1:0] mem [0:511];

    // Initialize with sample data
    integer i;
    initial begin
        for (i = 0; i < 512; i = i + 1)
            mem[i] = 32'h00000000;
        mem[0] = 32'h00000000;
        mem[1] = 32'h00000001;
        mem[2] = 32'h00000002;
        mem[3] = 32'h00000003;
        mem[4] = 32'h00000004;
        mem[5] = 32'h00000005;
        mem[6] = 32'h00000006;
        mem[7] = 32'h00000007;
    end

    // Word-aligned read (combinational)
    always @(*) begin
        if (MemRead)
            ReadData = mem[address[31:2]]; // word-aligned
        else
            ReadData = 32'h00000000;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (MemWrite)
            mem[address[31:2]] <= WriteData;
    end

endmodule
