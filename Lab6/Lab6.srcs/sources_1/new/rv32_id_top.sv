`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/17/2025 01:32:58 AM
// Design Name: 
// Module Name: rv32_id_top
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


module rv32_id_top
(
    input clk,
    input reset,
    // from if
    input [31:0] pc_in,
    input [31:0] iw_in,
    // register interface
    output [4:0] regif_rs1_reg,
    output [4:0] regif_rs2_reg,
    input [31:0] regif_rs1_data,
    input [31:0] regif_rs2_data,
    // data hazard: df from ex
    input df_ex_enable,
    input [4:0] df_ex_reg,
    input [31:0] df_ex_data,
    // data hazard: df from mem
    input df_mem_enable,
    input [4:0] df_mem_reg,
    input [31:0] df_mem_data,
    // data hazard: df from wb
    input df_wb_enable,
    input [4:0] df_wb_reg,
    input [31:0] df_wb_data,
    // to ex
    output reg [31:0] pc_out,
    output reg [31:0] iw_out,
    output reg [4:0] wb_reg_out,
    output reg wb_enable_out,
    output reg [31:0] rs1_data_out,
    output reg [31:0] rs2_data_out
    

);


assign regif_rs1_reg = iw_in[19:15];
assign regif_rs2_reg = iw_in[24:20];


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
//rs1_data_out
if (reset == 1)
    rs1_data_out <= 0;
else if (df_ex_enable == 1 && df_ex_reg == regif_rs1_reg)
    rs1_data_out <= df_ex_data;
else if (df_mem_enable == 1 && df_mem_reg == regif_rs1_reg)
    rs1_data_out <= df_mem_data;
else if (df_wb_enable == 1 && df_wb_reg == regif_rs1_reg)
    rs1_data_out <= df_wb_data;
else
    rs1_data_out <= regif_rs1_data;

always_ff @(posedge clk)
//rs2_data_out
if (reset == 1)
    rs2_data_out <= 0;
else if (df_ex_enable == 1 && df_ex_reg == regif_rs2_reg)
    rs2_data_out <= df_ex_data;
else if (df_mem_enable == 1 && df_mem_reg == regif_rs2_reg)
    rs2_data_out <= df_mem_data;
else if (df_wb_enable == 1 && df_wb_reg == regif_rs2_reg)
    rs2_data_out <= df_wb_data;
else
    rs2_data_out <= regif_rs2_data;


always_ff @(posedge clk)
//wb_reg_out
if (reset == 1)
    wb_reg_out <= 0;
else
    wb_reg_out <= iw_in[11:7];


always_ff @(posedge clk)
//wb_enable_out
if (reset == 1)
    wb_enable_out <= 0;
else
    case (iw_in[6:0])
        7'b0110011: wb_enable_out <= 1; // R-type
        7'b0000011: wb_enable_out <= 1; // I-type
        7'b1101111: wb_enable_out <= 1; // J-type
        7'b1100111: wb_enable_out <= 1; // I-type
        7'b0010011: wb_enable_out <= 1; // I-type
        7'b0110111: wb_enable_out <= 1; // U-type
        7'b0010111: wb_enable_out <= 1; // U-type
        7'b0001111: wb_enable_out <= 1; // Fence instructions
        default: wb_enable_out <= 0; // default case
        
           

    endcase

endmodule
