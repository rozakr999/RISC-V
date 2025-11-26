//Rezwana Karim Roza
//1001919948

module TOP(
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
     
    //Terminate all of the unused outputs or i/o's
    // assign LED = 10'b0000000000;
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
    
    logic clk = CLK100;
    logic [3:0] pb_q;
    logic [3:0] pb_qq;
    logic [11:0] sw_q;
    logic [11:0] sw_qq;
    
    logic [4:0] rs1_reg;
    logic [4:0] rs2_reg;
    logic [4:0] wb_reg;
    logic [31:0] wb_data;
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    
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


assign rs1_reg = sw_qq[9:5];
assign rs2_reg = sw_qq [4:0];
assign wb_reg = sw_qq[4:0];
assign wb_data = {16{sw_qq[11:10]}};

assign LED[3:0] = rs2_data[3:0];
assign LED[9:6] = rs1_data[3:0];

rv32i_regs regs1
( 
.clk(clk),
.reset (pb_qq[0]),

 .rs1_reg (rs1_reg),
 .rs2_reg (rs2_reg),
 .wb_enable (pb_qq[1]),
 .wb_reg (wb_reg),
 .wb_data (wb_data),  // 32-bit input (2 switches copied 16 times)   {s[11], s[10], s[11], s[10], s[11], s[10]..................}
 .rs1_data (rs1_data),
 .rs2_data (rs2_data)

 );

ila_0 your_instance_name (
	.clk(clk), 


	.probe0(rs1_reg), // input wire [4:0]  probe0  
	.probe1(rs2_reg), // input wire [4:0]  probe1 
	.probe2(wb_reg), // input wire [4:0]  probe2 
	.probe3(rs1_data), // input wire [31:0]  probe3 
	.probe4(rs2_data), // input wire [31:0]  probe4 
	.probe5(wb_data) // input wire [31:0]  probe5
);

    endmodule