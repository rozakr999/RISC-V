`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/17/2025 01:26:18 AM
// Design Name: 
// Module Name: rv32_if_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module rv32_if_top
(
     // system clock and synchronous reset 
    input clk,
    input reset,
    input jump_enable_in,
    input [31:0] jump_addr_in,
    input prev_jump,
    // memory interface
    output [31:2] memif_addr,
    input [31:0] memif_data,    
    // to id
    output reg [31:0] pc_out,
    output [31:0] iw_out // note this was registered in the memory already
);

// IF (pc)         0x00000000    0x00000004
// IF (memif_addr) 0x00000000    0x00000004
// IF (pc_q)       ??????????    0x00000000    0x00000004
// IF (pc_out)     ??????????    0x00000000    0x00000004
// IF (memif_data) ??????????    0x12345678    
// IF (iw_out)     ??????????    0x12345678

logic [31:0] pc_q; // delayed pc_out
logic [31:0] pc;
// step 1. define the PC_RESET constant
logic [31:0] PC_RESET = 32'h00000000;

assign iw_out = memif_data;
assign memif_addr = pc[31:2]; 
assign pc_out = pc_q; // connect the pc_out to the delayed pc_q
assign iw_out = memif_data; // connect the iw_out to the memif_data





//delaying the pc_out by 1 clock cycle
// step 9. implement the logic to increment the pc + 4 or reset to PC_RESET
always_ff @(posedge clk)
begin
    if (reset)
        pc <= PC_RESET; // reset to PC_RESET
    else if (jump_enable_in) // check if jump is enabled
        pc <= jump_addr_in; // jump to the specified address
    else if (memif_data == 32'h00100073 && !prev_jump) // check if EBREAK instruction
        pc <= pc; // stay at the same pc
    // check if jump is not enabled and not EBREAK
    else
        pc <= pc + 4; // increment by 
end


always_ff @(posedge clk)
begin
   if (reset)
       pc_q <= PC_RESET; // reset to PC_RESET
    else if (memif_data == 32'h00100073 && !prev_jump) // check if EBREAK instruction
       pc_q <= pc_q; // stay at the same pc
   else
       pc_q <= pc; // delay the pc_out by 1 clock cycle
end


endmodule
