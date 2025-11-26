module BlockRAM (
    // Clock
    input clk,
    input rst,
    input prev_jump,

    // Instruction port (RO)
    input [31:2] i_addr,
    output reg [31:0] i_rdata,

    // Data port (RW)
    input [31:2] d_addr,
    output reg [31:0] d_rdata,
    input d_we,
    input [3:0] d_be,
    input [31:0] d_wdata
);

logic [31:0] ram [(2**12)-1:0]; //2**15 = (32767 :0) 
// 32K Adresses
// Each Address - 32 bits
// Total Memory Size:
// - 32K x 32b (True to our Physical BlockRAM)
// - 32K x 4B  (True to our Physical BlockRAM)
// - 128  KB
// - 1024 Kb
// - 1    Mb



always_ff @(posedge clk)
begin
    // Instruction Port (i)
    if (rst)
        i_rdata <= 0;
    else if (i_rdata == 32'h00100073 && !prev_jump)
        i_rdata <= i_rdata;
    else
        i_rdata <= ram[i_addr];

    // Data Port (d)
    if (d_we)
    begin
        if (d_be[0])
            ram[d_addr][7:0] <= d_wdata[7:0]; 
        if (d_be[1])
            ram[d_addr][15:8] <= d_wdata[15:8];
        if (d_be[2])
            ram[d_addr][23:16] <= d_wdata[23:16];
        if (d_be[3])
            ram[d_addr][31:24] <= d_wdata[31:24];
    end
    
    else
        d_rdata <= ram[d_addr];  // Data read (RW)
end

initial
    $readmemh("ram.mem", ram);

endmodule
