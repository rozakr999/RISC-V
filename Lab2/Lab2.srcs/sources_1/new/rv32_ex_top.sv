`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/07/2025 11:42:06 PM
// Design Name: 
// Module Name: rv32_ex_top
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


module rv32_ex_top
(

 input clk,
 input reset,
 // from id
 input [31:0] pc_in,
 input [31:0] iw_in,
 input [31:0] rs1_data_in,
 input [31:0] rs2_data_in,
 // to mem
 output reg [31:0] alu_out

);


logic [31:0] alu_data;

 ALU alu
 (

 .pc_in (pc_in),
 .iw_in (iw_in),
 .rs1_data_in( rs1_data_in),
 .rs2_data_in (rs2_data_in),


 .alu_out (alu_data)
);

always_ff @(posedge clk)
begin
if (reset)
    alu_out <= 32'b0; 
else
    alu_out <= alu_data ;

end

   
endmodule
