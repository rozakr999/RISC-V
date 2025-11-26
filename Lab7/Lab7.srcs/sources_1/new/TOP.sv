`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/17/2025 12:41:59 AM
// Design Name: 
// Module Name: TOP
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


// KEY0 = (PB[0])
    
module TOP (
    input CLK100,           // 100 MHz clock input

    output [9:0] LED,       // RGB1, RGB0, LED 9..0 placed from left to right
    output [2:0] RGB0,      
    output [2:0] RGB1,
    output [3:0] SS_ANODE,   // Anodes 3..0 placed from left to right
    output [7:0] SS_CATHODE, // Bit order: DP, G, F, E, D, C, B, A
    input [11:0] SW,         // SWs 11..0 placed from left to right
    input [3:0] PB,          // PBs 3..0 placed from left to right
    inout [23:0] GPIO,       // PMODA-C 1P, 1N, ... 3P, 3N order
    output [3:0] SERVO,      // Servo outputs
    output PDM_SPEAKER,      // PDM signals for mic and speaker
    input PDM_MIC_DATA,      
    output PDM_MIC_CLK,
    output ESP32_UART1_TXD,  // WiFi/Bluetooth serial interface 1
    input ESP32_UART1_RXD,
    output IMU_SCLK,         // IMU spi clk
    output IMU_SDI,          // IMU spi data input
    input IMU_SDO_AG,        // IMU spi data output (accel/gyro)
    input IMU_SDO_M,         // IMU spi data output (mag)
    output IMU_CS_AG,        // IMU cs (accel/gyro) 
    output IMU_CS_M,         // IMU cs (mag)
    input IMU_DRDY_M,        // IMU data ready (mag)
    input IMU_INT1_AG,       // IMU interrupt (accel/gyro)
    input IMU_INT_M,         // IMU interrupt (mag)
    output IMU_DEN_AG        // IMU data enable (accel/gyro)
);

// Unused Blackboard Pins

assign LED = 10'b0000000000;
assign RGB0 = 3'b000;
assign RGB1 = 3'b000;
assign SS_ANODE = 4'b0000;
assign SS_CATHODE = 8'b11111111;
assign GPIO = 24'bzzzzzzzzzzzzzzzzzzzzzzzz;
assign SERVO = 4'b0000;
assign PDM_SPEAKER = 1'b0;
assign PDM_MIC_CLK = 1'b0;
assign ESP32_UART1_TXD = 1'b0;
assign IMU_SCLK = 1'b0;
assign IMU_SDI = 1'b0;
assign IMU_CS_AG = 1'b1;
assign IMU_CS_M = 1'b1;
assign IMU_DEN_AG = 1'b0;


assign clk= CLK100;
logic [3:0] pb_q;
logic [3:0] pb_qq;
logic [11:0] sw_q;
logic [11:0] sw_qq;
logic [31:2] memif_addr;
logic [31:0] memif_data;
logic [31:0] pc_if;
logic [31:0] pc_id;
logic [31:0] iw_id;
logic [4:0] rs1_reg;
logic [4:0] rs2_reg;
logic [31:0] rs1_data;
logic [31:0] rs2_data;
logic [31:0] pc_ex;
logic [31:0] iw_ex;
logic [31:0] rs1_data_ex;
logic [31:0] rs2_data_ex;
logic [4:0] wb_reg_ex;
logic wb_enable_ex;
logic [31:0] pc_mem;
logic [31:0] iw_mem;
logic [31:0] alu_ex;
logic [31:0] alu_out_mem;
logic [4:0] wb_reg_mem;
logic wb_enable_mem;
logic [31:0] pc_wb;
logic [31:0] iw_wb;
logic [31:0] alu_wb;
logic [4:0] wb_reg_wb;
logic wb_enable_wb;
logic [31:0] wb_data_wb;
logic [31:0] regif_wb_data;
logic regif_wb_enable;
logic [4:0] regif_wb_reg;
logic jump_enable;
logic [31:0] jump_addr;
logic prev_jump;

assign pc_if = {memif_addr, 2'b00};

//synchronizer
always_ff @(posedge clk)
begin
   pb_q <= PB;
   pb_qq <= pb_q;
end    
    
always_ff @(posedge clk)
begin
   sw_q <= SW;
   sw_qq <= sw_q;
end    


rv32i_regs rvr 
( 
    .clk(clk),
    .reset(pb_qq[0]),
    .rs1_reg(rs1_reg),
    .rs2_reg(rs2_reg),
    .wb_enable(regif_wb_enable),
    .wb_reg(regif_wb_reg),
    .wb_data(regif_wb_data),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data)
 );

 BlockRAM ram
(
    .clk(clk),
    .rst(pb_qq[0]),
    .prev_jump(prev_jump),
    .i_addr(memif_addr),
    .i_rdata( memif_data),
    .d_addr(),
    .d_rdata( ),
    .d_we(),
    .d_be(),
    .d_wdata()
);

rv32_if_top if_top
(
    .clk(clk),
    .reset(pb_qq[0]),
    .memif_addr(memif_addr),
    .memif_data( memif_data),
    .pc_out(pc_id),
    .iw_out(iw_id),
    .jump_enable_in(jump_enable),// to check if jump is enabled
    .jump_addr_in(jump_addr), // to jump to the address for JAL or JALR
    .prev_jump(prev_jump) // to check if the previous jump was taken
);

rv32_id_top id_top
(
    .clk(clk),
    .reset(pb_qq[0]),
    .pc_in(pc_id),
    .iw_in(iw_id),
    .regif_rs1_reg(rs1_reg),
    .regif_rs2_reg(rs2_reg),
    .regif_rs1_data(rs1_data),
    .regif_rs2_data(rs2_data),
    // from ex
    .df_ex_enable(wb_enable_ex),
    .df_ex_reg(wb_reg_ex),
    .df_ex_data(alu_ex),
    // from mem
    .df_mem_enable(wb_enable_mem),
    .df_mem_reg(wb_reg_mem),
    .df_mem_data(alu_out_mem),
    // from wb
    .df_wb_enable(wb_enable_wb),
    .df_wb_reg(wb_reg_wb),
    .df_wb_data(alu_wb),
    .pc_out(pc_ex),
    .iw_out(iw_ex),
    .wb_reg_out(wb_reg_ex),
    .wb_enable_out(wb_enable_ex),
    .rs1_data_out(rs1_data_ex),
    .rs2_data_out(rs2_data_ex),
    .jump_enable_out(jump_enable), // to check if jump is enabled
    .jump_addr_out(jump_addr),
    .prev_jump(prev_jump)
);

rv32_ex_top ex_top
(
    .clk(clk),
    .reset(pb_qq[0]),
    .pc_in(pc_ex),
    .iw_in(iw_ex),
    .rs1_data_in(rs1_data_ex),
    .rs2_data_in(rs2_data_ex),
    .wb_reg_in(wb_reg_ex),
    .wb_enable_in(wb_enable_ex),
    .pc_out(pc_mem),
    .iw_out(iw_mem),
    .alu_ex(alu_ex),
    .alu_out(alu_out_mem),
    .wb_reg_out(wb_reg_mem),
    .wb_enable_out(wb_enable_mem)
);


rv32_mem_top mem_top
(
    .clk(clk),
    .reset(pb_qq[0]),
    .pc_in(pc_mem),
    .iw_in(iw_mem),
    .alu_in(alu_out_mem),
    .wb_reg_in(wb_reg_mem),
    .wb_enable_in(wb_enable_mem),
    .pc_out(pc_wb),
    .iw_out(iw_wb),
    .alu_out(alu_wb),
    .wb_reg_out(wb_reg_wb),
    .wb_enable_out(wb_enable_wb)
);

rv32_wb_top wb_top
(
    .clk(clk),
    .reset(pb_qq[0]),
    .pc_in(pc_wb),
    .iw_in(iw_wb),
    .alu_in(alu_wb),
    .wb_reg_in(wb_reg_wb),
    .wb_enable_in(wb_enable_wb),
    .regif_wb_enable(regif_wb_enable),
    .regif_wb_reg(regif_wb_reg),
    .regif_wb_data(regif_wb_data)
);

ila_0 ila
(
    .clk(clk),                     // input wire clk    
    .probe0(pb_qq[0]),             // input wire [0:0]   probe0 (trigger)
    .probe1(pc_if),                // input wire [31:0]  probe1 (data)
    .probe2(pc_id),                // input wire [31:0]  probe2 (data)
    .probe3(iw_id),                // input wire [31:0]  probe3 (data)
    .probe4(rs1_reg),              // input wire [4:0]   probe4 .....
    .probe5(rs1_data),             // input wire [31:0]  probe5 .....
    .probe6(rs2_reg),              // input wire [4:0]   probe6 .....
    .probe7(rs2_data),             // input wire [31:0]  probe7
    .probe8(pc_ex),                // input wire [31:0]  probe8
    .probe9(iw_ex),                // input wire [31:0]  probe9
    .probe10(pc_mem),              // input wire [31:0]  probe10
    .probe11(iw_mem),              // input wire [31:0]  probe11
    .probe12(pc_wb),               // input wire [31:0]  probe12
    .probe13(iw_wb),               // input wire [31:0]  probe13
    .probe14(regif_wb_reg),        // input wire [4:0]   probe14
    .probe15(regif_wb_data),       // input wire [31:0]  probe15
    .probe16(regif_wb_enable)      // input wire [0:0]   probe16
);
 


endmodule