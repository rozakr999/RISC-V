`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/17/2025 01:35:09 AM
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
    input [4:0] wb_reg_in,
    input wb_enable_in,
    // to mem
    output reg [31:0] pc_out,
    output reg [31:0] iw_out,
    output     [31:0] alu_ex,
    output reg [31:0] alu_out,
    output reg [4:0] wb_reg_out,
    output reg wb_enable_out


);

always @(posedge clk)
if (reset == 1)
    alu_out <= 0;
else
    alu_out <= alu_ex;
 
 always_ff @(posedge clk)
 begin
    if (reset == 1)
        wb_reg_out <= 0;
    else
      wb_reg_out <= wb_reg_in;

    if (reset == 1)
        wb_enable_out <= 0;
    else
          wb_enable_out <= wb_enable_in;
 end


//instantiating the ALU
ALU alu(
    .pc_in(pc_in),
    .iw_in(iw_in),
    .rs1_data_in(rs1_data_in),
    .rs2_data_in(rs2_data_in),
    .alu_out(alu_ex)
);


always_ff @(posedge clk)
//pc_out
if (reset == 1)
    pc_out <= 0;
else
    pc_out <= pc_in;


always_ff @(posedge clk)
//iw_out
if (reset == 1)
    iw_out <= 0;
else
    iw_out <= iw_in;

endmodule






 module rv32_mem_top
 (
    input clk,
    input reset,
    
    // from ex
    input [31:0] pc_in,
    input [4:0] wb_reg_in,
    input wb_enable_in,
    input [31:0] iw_in,
    input [31:0] alu_in,
    // to wb
    output reg [31:0] pc_out,
    output reg [31:0] iw_out,
    output reg [31:0] alu_out,
    output reg [4:0] wb_reg_out,
    output reg wb_enable_out

   
 );

 always_ff @(posedge clk)
//pc_out
if (reset == 1)
    pc_out <= 0;
else
    pc_out <= pc_in;


always_ff @(posedge clk)
//iw_out
if (reset == 1)
    iw_out <= 0;
else
    iw_out <= iw_in;


always_ff @(posedge clk)
//alu_out
if (reset == 1)
    alu_out <= 0;
else
    alu_out <= alu_in;


always_ff @(posedge clk)
//wb_reg_out
if (reset == 1)
    wb_reg_out <= 0;
else
    wb_reg_out <= wb_reg_in;


always_ff @(posedge clk)
//wb_enable_out
if (reset == 1)
    wb_enable_out <= 0;
else
    wb_enable_out <= wb_enable_in;

 endmodule


 module rv32_wb_top
 ( // system clock and synchronous reset 
    input clk,
    input reset,
    // from mem
    input [31:0] pc_in,
    input [31:0] iw_in,
    input [31:0] alu_in,
    input [4:0] wb_reg_in,
    input wb_enable_in,
    // register interface
    output regif_wb_enable,
    output [4:0] regif_wb_reg,
    output [31:0] regif_wb_data
);

assign regif_wb_enable = wb_enable_in;
assign regif_wb_reg = wb_reg_in;
assign regif_wb_data = alu_in;

endmodule

