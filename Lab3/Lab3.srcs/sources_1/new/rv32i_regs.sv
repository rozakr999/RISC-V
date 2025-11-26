//Rezwana Karim Roza
//1001919948


module rv32i_regs
( 
  input clk,
input reset,
// inputs
input [4:0] rs1_reg,
 input [4:0] rs2_reg,
 input wb_enable,
 input [4:0] wb_reg,
 input [31:0] wb_data,
// outputs
output [31:0] rs1_data,
 output [31:0] rs2_data

 );

// register file

logic [31:0] reg1 [31:0];

always_ff @( posedge clk )
begin 
if (reset ==1)
for (int i = 0; i < 32; i++)
reg1[i] <= 0;
else if (wb_reg !=0 && wb_enable)
for (int i = 0; i < 32; i++)
if (i == wb_reg)
reg1[i] <= wb_data;
else 
reg1[i] <= reg1[i];
end

assign rs1_data = reg1[rs1_reg]; 
assign rs2_data = reg1[rs2_reg];
endmodule