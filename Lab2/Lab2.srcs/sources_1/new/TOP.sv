// Combo logic example for Xilinx XUP Blackboard rev D (combo_logic.sv)
// Jason Losh
//
// Switch inputs
//   mode on SW[11:10]
//   a on SW[3:0]
//   b on SW[7:4]
// Onboard LEDs
//   mode 0: {d, c}
//   mode 1: {6'b0, gt, lt, eq, ne}
//   mode 2: {7'b0, count}
//   mode 3: SW[9:0]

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
    
    logic clk= CLK100;
    logic [3:0] pb_q;
    logic [3:0] pb_qq;
    logic [11:0] sw_q;
    logic [11:0] sw_qq;
    
    logic [31:0] iw_in;
    logic [31:0] pc_in;
    logic [31:0]  rs1_data_in;
    logic [31:0]  rs2_data_in;
    logic [31:0] alu_out;
    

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
   
   ila_0 riscv (
	.clk(clk), // input wire clk


	.probe0(iw_in), // input wire [31:0]  probe0  
	.probe1(pc_in), // input wire [31:0]  probe1 
	.probe2(rs1_data_in), // input wire [31:0]  probe2 
	.probe3(rs2_data_in), // input wire [31:0]  probe3 
	.probe4(alu_out) // input wire [31:0]  probe4
);
    
 rv32_ex_top ex

(
 .clk (CLK100),
 .reset (pb_qq[0]),
 // from id
 .pc_in(pc_in),
 .iw_in(iw_in),
 .rs1_data_in( rs1_data_in),
 .rs2_data_in( rs2_data_in),
 // to mem
 .alu_out (alu_out)

);
    
 always_comb

case (sw_qq[4:0])
 5'b0000:  // 0 //Add
    
begin
   iw_in = 32'h00000033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h00000001;
   rs2_data_in = 32'h00000002;
// expected output = 32'h00000003
   

end

5'b0001:  // 1 //Subtract
begin
   iw_in = 32'h40000033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000A;
   rs2_data_in = 32'h00000002;
//expected output = 32'h00000008

end

5'b0010:  // 2 //SLL
begin
   iw_in = 32'h00001033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h00000001;
   rs2_data_in = 32'h00000002;
// expected output = 32'h00000004

end

5'b0011:  // 3 //SLT
begin
   iw_in = 32'h00002033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'hffffffff;
   rs2_data_in = 32'h00000002;  
// expected output = 32'h00000001
end 

5'b0100:  // 4 //SLTU
begin
   iw_in = 32'h00003033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'hffffffff;
   rs2_data_in = 32'h00000002;
// expected output = 32'h00000000
end

5'b0101:  // 5 //XOR    
begin
   iw_in = 32'h00004033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h0000000A;   
// expected output = 32'h00000005  
end

5'b0110:  // 6 //SRL
begin
   iw_in = 32'h00005033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000002;
// expected output = 32'h00000003 1111 1111 >> 10 = 0000 0011

end

5'b0111:  // 7 //SRA
begin
   iw_in = 32'h40005033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h8000000F;
   rs2_data_in = 32'h00000002;
// expected output = 32'hC0000003 1111 1111 >> 10 = 1100 0011
end

5'b1000:  // 8 //OR
begin
   iw_in = 32'h00006033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h0000000A;
// expected output = 32'h0000000F 0000 1111 | 0000 1010 = 0000 1111 
end

5'b1001:  // 9 //AND
begin
   iw_in = 32'h00007033;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h0000000A;
// expected output = 32'h0000000A 0000 1010 & 0000 1111 = 0000 1010
end

5'b1010:  // 10 //JALR 
begin
   iw_in = 32'h00000067;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F
end


5'b1011:  // 11 //LB
begin
   iw_in = 32'h80000003;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h00000003;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F 
//800
// 1000 0000 0000
//1111 1111 1111 1111 1111 1000 0000 0000 
// fffff803
end

5'b1100:  // 12 //LH
begin
   iw_in = 32'h00010003;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F

end

5'b1101:  // 13 //LW
begin
   iw_in = 32'h00020003;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F
end

5'b1110:  // 14 // LBU
begin
   iw_in = 32'h00030003;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F
end

5'b1111:  // 15 // LHU
begin
   iw_in = 32'h00040003;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F
end

5'b10000:  // 16 //ADDI
begin
   iw_in = 32'h00200013 ;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h00000001;
   rs2_data_in = 32'h00000002;
// expected output =  32'h00000003
end

5'b10001:  // 17 //SLTI
begin
   iw_in = 32'h00202013;
   pc_in = 32'h00000000;
   rs1_data_in = 32'hffffffff;
   rs2_data_in = 32'h00000000;
// expected output = 32'h00000001
end

5'b10010:  // 18 //SLTIU
begin
   iw_in = 32'h00203013;
   pc_in = 32'h00000000;
   rs1_data_in = 32'hffffffff;
   rs2_data_in = 32'h00000000;
// expected output = 32'h00000000
end

5'b10011:  // 19 //XORI
begin
   iw_in = 32'h00a04013;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h00000005  1111 ^ 1010 = 0101
end

5'b10100:  // 20 //ORI
begin
   iw_in = 32'h00006013;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000F
end

5'b10101:  // 21 //ANDI
begin
   iw_in = 32'h00a07013 ;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h0000000A
end

5'b10110:  // 22 //SLLI

begin
   iw_in = 32'h00201013;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h00000001;
   rs2_data_in = 32'h00000000;
// expected output = 32'h00000004   0001 0100
 end

5'b10111:  // 23 //SRLI
begin
   iw_in = 32'h00205013;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h00000003 1111 >> 2 = 0011  
end

5'b11000:  // 24 //SRAI
begin
   iw_in = 32'h40205013 ; // encode 2
   pc_in = 32'h00000000;
   rs1_data_in = 32'h8000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'hC0000003  1111 0011
end


5'b11001:  // 25 // SB
begin
   iw_in = 32'hfe000823 ;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'hffffffff 0x010    1111 0000 0000 
end

5'b11010:  // 26 // SH
begin
   iw_in = 32'hfe001823 ;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'hffffffff 0x010    1111 0000 0000
end

5'b11011:  // 27 // SW
begin
   iw_in = 32'hfe002823 ;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'hffffffff 0x010    1111 0000 0000
end


5'b11100:  // 28 // LUI
begin
   iw_in = 32'h12345037;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h12345000
end

5'b11101:  // 29 // AUIPC
begin
   iw_in = 32'h12345017;
   pc_in = 32'h00000000;
   rs1_data_in = 32'h0000000F;
   rs2_data_in = 32'h00000000;
// expected output = 32'h12345003

end


5'b11110:  // 30 // JAL
begin
   iw_in = 32'hff1ff06f ;
   pc_in = 32'h00000003;
   rs1_data_in = 32'h00000003;
   rs2_data_in = 32'h00000000;
// expecteD output = 32'hFFFFFFF3
end

endcase


endmodule
