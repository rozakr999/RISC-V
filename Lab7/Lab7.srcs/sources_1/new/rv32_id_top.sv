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
    output reg [31:0] rs2_data_out,
    output reg jump_enable_out, // to indicate if a jump is needed
    output reg prev_jump,
    output reg[31:0] jump_addr_out // to indicate the jump address for JAL or JALR

);

logic [31:0] iw;
logic [6:0] opcode;
logic [2:0] funct3;
assign regif_rs1_reg = iw[19:15];
assign regif_rs2_reg = iw[24:20];
assign opcode = iw[6:0];
assign funct3 = iw[14:12];

logic [31:0] rs1_data_wire;
logic [31:0] rs2_data_wire;

assign iw = (prev_jump) ? 32'h00000013 : iw_in; // if jump is enabled, use the instruction from the previous cycle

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
    iw_out <= iw;

// rs1_data_wire
always_comb
    if (df_ex_enable == 1 && df_ex_reg == regif_rs1_reg)
        rs1_data_wire = df_ex_data; // use the data from ex stage
    else if (df_mem_enable == 1 && df_mem_reg == regif_rs1_reg)
        rs1_data_wire = df_mem_data; // use the data from mem stage
    else if (df_wb_enable == 1 && df_wb_reg == regif_rs1_reg)
        rs1_data_wire = df_wb_data; // use the data from wb stage
    else
        rs1_data_wire = regif_rs1_data; // use the original data from register file

// rs2_data_wire
always_comb
    if (df_ex_enable == 1 && df_ex_reg == regif_rs2_reg)
        rs2_data_wire = df_ex_data; // use the data from ex stage
    else if (df_mem_enable == 1 && df_mem_reg == regif_rs2_reg)
        rs2_data_wire = df_mem_data; // use the data from mem stage
    else if (df_wb_enable == 1 && df_wb_reg == regif_rs2_reg)
        rs2_data_wire = df_wb_data; // use the data from wb stage
    else
        rs2_data_wire = regif_rs2_data; // use the original data from register file

always_ff @(posedge clk)
//rs1_data_out
if (reset == 1)
    rs1_data_out <= 0;
else
    rs1_data_out <= rs1_data_wire;

always_ff @(posedge clk)
//rs2_data_out
if (reset == 1)
    rs2_data_out <= 0;
else
    rs2_data_out <= rs2_data_wire;


always_ff @(posedge clk)
//wb_reg_out
if (reset == 1)
    wb_reg_out <= 0;
else
    wb_reg_out <= iw[11:7];


always_ff @(posedge clk)
//wb_enable_out
if (reset == 1)
    wb_enable_out <= 0;
else
    case (iw[6:0])
        7'b0110011, // R-type
        7'b0000011, // I-type
        7'b1101111, // J-type
        7'b1100111, // I-type
        7'b0010011, // I-type
        7'b0110111, // U-type
        7'b0010111, // U-type
        // if register rd is not 0, enable write back
        7'b0001111: wb_enable_out <= iw[11:7] != 5'd0; 
        default: wb_enable_out <= 0; // default case
        
    endcase


always_comb 
begin
// jump_enable_out
if (opcode == 7'b1101111) // JAL
    jump_enable_out = 1; // jump is enabled
else if (opcode == 7'b1100111) // JALR
    jump_enable_out = 1; // jump is enabled
else if (opcode == 7'b1100011) // BEQ, BNE, BLT, BGE, BLTU, BGEU
    begin
        if (funct3 == 3'b000) // BEQ
            jump_enable_out = (rs1_data_wire == rs2_data_wire);
        else if (funct3 == 3'b001) // BNE
            jump_enable_out = (rs1_data_wire != rs2_data_wire);
        else if (funct3 == 3'b100) // BLT
            jump_enable_out = ($signed(rs1_data_wire) < $signed(rs2_data_wire));
        else if (funct3 == 3'b101) // BGE
            jump_enable_out = ($signed(rs1_data_wire) >= $signed(rs2_data_wire));
        else if (funct3 == 3'b110) // BLTU
            jump_enable_out = (rs1_data_wire < rs2_data_wire);
        else if (funct3 == 3'b111) // BGEU
            jump_enable_out = (rs1_data_wire >= rs2_data_wire);
        else
            jump_enable_out = 0; // no jump
    end
else
    jump_enable_out = 0; // no jump
end

// addr_jal = {{12{iw[31]}}, iw[19:12], iw[20], iw[30:21], 1'b0};
// addr_jalr = {{20{iw[31]}}, iw[31:20]};
// addr_branch = {{20{iw[31]}}, iw[7], iw[30:25], iw[11:8], 1'b0};

// calculate the jump address for JAL and JALR and branch instructions
always_comb
if (opcode == 7'b1101111) // JAL
    begin
        // JAL instruction
        jump_addr_out = pc_in + {{12{iw[31]}}, iw[19:12], iw[20], iw[30:21], 1'b0}; // calculate the jump address for JAL
    end
else if (opcode == 7'b1100111) // JALR
    begin
        // JALR instruction
        jump_addr_out = rs1_data_wire + {{20{iw[31]}}, iw[31:20]}; // ensure the address is even
    end
else if (opcode == 7'b1100011) // branch instructions
    begin
        jump_addr_out = pc_in + {{20{iw[31]}}, iw[7], iw[30:25], iw[11:8], 1'b0}; // calculate the branch address
    end
else 
    jump_addr_out = 0; // default case for no jump

always_ff @(posedge clk)
if (reset == 1)
    prev_jump <= 0;
else
    prev_jump <= jump_enable_out; // store the previous jump enable state




endmodule
