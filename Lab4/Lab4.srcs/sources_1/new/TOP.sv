`timescale 1ns / 1ps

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

// Interface Wires/Flip Flops
logic [31:0] iaddrcount;
logic [31:0] irdata;
logic [31:0] drdata;
logic [31:0] dataout;
logic [31:0] dwdata;
logic [4:0] testcount;
logic [31:0] alu_out;
logic [31:0] alu_out_q;
logic [31:0] rs2;
logic [1:0] width;
logic [1:0] width_q;
logic [3:0] be;
logic unsigned_flag;
logic unsigned_flag_q;
logic we;

parameter LOOP_ADDRESS = 32'h80;

// Instruciton Address Counter
always_ff @(posedge CLK100)
    iaddrcount <= (iaddrcount + 32'd4) % LOOP_ADDRESS;

// Test Block Logic (Repeat 0-31)
always_ff @(posedge CLK100)
    testcount <= testcount + 5'd1;

// Width
// 00: Byte
// 01: Half-Word
// 10: Word

always_comb
begin
    case (testcount)

        // Test 1 - Write 0xDCBA9876 (Data) to 0x00000010 (Address)
        // Word Write

        // Write 0xDCBA9876 (Word) to 0x00000010 (Address)
        5'd0: begin
            alu_out <= 32'h0000_0010;  // Address       - 0x10
            rs2 <= 32'hDCBA_9876;      // Data          - 0xDCBA9876
            width <= 2'b10;            // Width         - 32 Bit Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Read 0xDCBA9876 (Word) from 0x00000010 (Address)
        5'd1: begin
            alu_out <= 32'h0000_0010;  // Address       - 0x10
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b10;            // Width         - 32 Bit Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Word
            we <= 1'b0;                // Operation     - Read
        end

        // Test 2 - Write 0xAABBCCDD (Data) to 0x00000014 (Address)
        // Half Word Write

        // Write 0x0000CCDD (Half Word) to 0x00000014 (Address)
        5'd2: begin
            alu_out <= 32'h0000_0014;  // Address       - 0x14
            rs2 <= 32'h0000_CCDD;      // Data          - 0xCCDD
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Write 0x0000AABB (Half Word) to 0x00000016 (Address)
        5'd3: begin
            alu_out <= 32'h0000_0016;  // Address       - 0x16
            rs2 <= 32'h0000_AABB;      // Data          - 0xAABB
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Read 0xAABBCCDD (Word) from 0x00000014 (Address)
        5'd4: begin
            alu_out <= 32'h0000_0014;  // Address       - 0x14
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b10;            // Width         - 32 Bit Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Read
            we <= 1'b0;                // Operation     - Read
        end

        // Test 3 - Write 0x00EEFF00 (Data) to 0x00000018 (Address)
        // Half Word Write

        // Write 0x0000EEFF (Half Word) to 0x00000019 (Address)
        5'd5: begin
            alu_out <= 32'h0000_0019;  // Address       - 0x19
            rs2 <= 32'h0000_EEFF;      // Data          - 0x0000EEFF
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Read 0x00EEFF00 (Word) from 0x00000018 (Address)
        5'd6: begin
            alu_out <= 32'h0000_0018;  // Address       - 0x18
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b10;            // Width         - 32 Bit Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Read
            we <= 1'b0;                // Operation     - Read
        end

        // Test 4 - Write 0x12345678 (Data) to 0x0000001C (Address)
        // Byte Write

        // Write 0x00000078 (Byte) to 0x0000001C (Address)
        5'd7: begin
            alu_out <= 32'h0000_001C;  // Address       - 0x1C
            rs2 <= 32'h0000_0078;      // Data          - 0x78
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Write 0x00000056 (Byte) to 0x0000001D (Address)
        5'd8: begin
            alu_out <= 32'h0000_001D;  // Address       - 0x1D
            rs2 <= 32'h0000_0056;      // Data          - 0x56
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Write 0x00000034 (Byte) to 0x0000001E (Address)
        5'd9: begin
            alu_out <= 32'h0000_001E;  // Address       - 0x1E
            rs2 <= 32'h0000_0034;      // Data          - 0x34
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Write 0x00000012 (Byte) to 0x0000001F (Address)
        5'd10: begin
            alu_out <= 32'h0000_001F;  // Address       - 0x1F
            rs2 <= 32'h0000_0012;      // Data          - 0x12
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Write
            we <= 1'b1;                // Operation     - Write
        end

        // Read 0x12345678 (Word) from 0x0000001C (Address)
        5'd11: begin
            alu_out <= 32'h0000_001C;  // Address       - 0x1C
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b10;            // Width         - 32 Bit Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Read
            we <= 1'b0;                // Operation     - Read
        end

        // Test 5 - Read 0xDCBA9876 (Unsigned Bytes) from 0x00000010 (Address)
        // Byte Read (Unsigned)

        // Read 0x76 (Unsigned Byte) from 0x00000010 (Address)
        5'd12: begin
            alu_out <= 32'h0000_0010;  // Address       - 0x10
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0x98 (Unsigned Byte) from 0x00000011 (Address)
        5'd13: begin
            alu_out <= 32'h0000_0011;  // Address       - 0x11
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xBA (Unsigned Byte) from 0x00000012 (Address)
        5'd14: begin
            alu_out <= 32'h0000_0012;  // Address       - 0x12
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xDC (Unsigned Byte) from 0x00000013 (Address)
        5'd15: begin
            alu_out <= 32'h0000_0013;  // Address       - 0x13
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Test 6 - Read 0xDCBA9876 (Signed Bytes) from 0x00000010 (Address)
        // Byte Read (Signed)

        // Read 0x76 (Signed Byte) from 0x00000010 (Address)
        5'd16: begin
            alu_out <= 32'h0000_0010;  // Address       - 0x10
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0x98 (Signed Byte) from 0x00000011 (Address)
        5'd17: begin
            alu_out <= 32'h0000_0011;  // Address       - 0x11
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xBA (Signed Byte) from 0x00000012 (Address)

        5'd18: begin
            alu_out <= 32'h0000_0012;  // Address       - 0x12
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xDC (Signed Byte) from 0x00000013 (Address)
        5'd19: begin
            alu_out <= 32'h0000_0013;  // Address       - 0x13
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b00;            // Width         - 8 Bit Byte
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // Test 7 - Read 0x00EEFF00 (Unsigned Half Words) from 0x00000018 (Address)
        // Half Word Read (Unsigned)

        // Read 0xFF00 (Unsigned Half Word) from 0x00000018 (Address)
        5'd20: begin
            alu_out <= 32'h0000_0018;  // Address       - 0x18
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xEEFF (Unsigned Half Word) from 0x00000019 (Address)
        5'd21: begin
            alu_out <= 32'h0000_0019;  // Address       - 0x19
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xEEFF (Unsigned Half Word) from 0x0000001A (Address)
        5'd22: begin
            alu_out <= 32'h0000_001A;  // Address       - 0x1A
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b1;     // Unsigned Flag - Read as Unsigned
            we <= 1'b0;                // Operation     - Read
        end

        // Test 8 - Read 0x00EEFF00 (Signed Half Words) from 0x00000018 (Address)
        // Half Word Read (Signed)

        // Read 0xFF00 (Signed Half Word) from 0x00000018 (Address)
        5'd23: begin
            alu_out <= 32'h0000_0018;  // Address       - 0x18
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xEEFF (Signed Half Word) from 0x00000019 (Address)
        5'd24: begin
            alu_out <= 32'h0000_0019;  // Address       - 0x19
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // Read 0xEEFF (Signed Half Word) from 0x0000001A (Address)
        5'd25: begin
            alu_out <= 32'h0000_001A;  // Address       - 0x1A
            rs2 <= 32'h0000_0000;      // Data          - Unused for Read
            width <= 2'b01;            // Width         - 16 Bit Half Word
            unsigned_flag <= 1'b0;     // Unsigned Flag - Read as Signed
            we <= 1'b0;                // Operation     - Read
        end

        // 26-31
        default: begin
            alu_out <= 32'h0000_ffff;  // Address       - 0x00
            rs2 <= 32'h0000_0000;      // Data          - 0x00000000
            width <= 2'b10;            // Width         - 32 Bit word
            
            unsigned_flag <= 1'b1;     // Unsigned Flag - None for Read
            we <= 1'b0;                // Operation     - Read
        end
    endcase
end

// Byte Data = 0x12 @ Addr = 0x10
// Byte Data = 0x34 @ Addr = 0x12
// 0x__ 34 __ 12  

// Shitft In Logic
always_comb begin
    case (width)
        2'b00: begin
        // Byte or 8-bit
            case (alu_out[1:0])
                2'b00: begin
                    be = 4'b0001;
                    dwdata = {24'd0, rs2[7:0]};
                
                // (Preshifted Data) 00000012 -> (Addr) 0x10
                // (Newshifted Data) 00000012 

                end
                2'b01: begin
                    be = 4'b0010;
                    dwdata = {16'd0, rs2[7:0], 8'd0};   

                // (Preshifted Data) 00000012 -> (Addr) 0x11
                // (Newshifted Data) 00001200 

                end
                2'b10: begin
                    be = 4'b0100;
                    dwdata = {8'd0, rs2[7:0], 16'd0};
                end

                // (Preshifted Data) 00000012 -> (Addr) 0x12
                // (Newshifted Data) 00120000 

                2'b11: begin
                    be = 4'b1000;
                    dwdata = {rs2[7:0], 24'd0};
                end

                // (Preshifted Data) 00000012 -> (Addr) 0x13
                // (Newshifted Data) 12000000 

            endcase
        end
        2'b01: begin
        // Halfword or 16-bit
            case (alu_out[1:0])
                2'b00: begin
                    be = 4'b0011;
                    dwdata = {16'd0, rs2[15:0]};
                end
                2'b01: begin
                    be = 4'b0110;
                    dwdata = {8'd0, rs2[15:0], 8'd0};
                end
                2'b10: begin
                    be = 4'b1100;
                    dwdata = {rs2[15:0], 16'd0};
                end
                default: begin
                    be = 4'b0000;
                    dwdata = 32'd0;
                end
            endcase
        end

        2'b10: begin
        // Word or 32-bit
                be = 4'b1111;
                dwdata = rs2;
        end
        
        default: begin
            be = 4'b0000;
            dwdata = 32'd0;
        end
    endcase
end



// BlockRAM Module
BlockRAM ram
(
    .clk(CLK100),
    .i_addr(iaddrcount[31:2]),
    .i_rdata(irdata),
    .d_addr(alu_out[31:2]),
    .d_rdata(drdata),
    .d_we(we),
    .d_be(be),
    .d_wdata(dwdata)
);

 
// [31:0] - Addressing Bytes
// 0000 (0)
// 0001 (1)
// 0010 (2)
// 0011 (3)
// 0100 (4)
// 0101 (5)
// 0110 (6)
// 0111 (7)
// 1000 (8)
// 1001 (9)
// 1010 (10)
// 1011 (11)
// 1100 (12)
// 1101 (13)
// 1110 (14)
// 1111 (15)

// [31:1] - Addressing Half Words
// 0000 (0)
// 0010 (2)
// 0100 (4)
// 0110 (6)
// 1000 (8)
// 1010 (10)
// 1100 (12)
// 1110 (14)

// [31:2] - Addressing Words
// 0000 (0)
// 0100 (4)
// 1000 (8)
// 1100 (12)


// Shift Out Logic
always_ff @(posedge CLK100) begin
    alu_out_q <= alu_out;
    width_q <= width;
    unsigned_flag_q <= unsigned_flag;
end

always_comb begin
    case (width_q)
        2'b00:
        // Byte or 8-bit
            case (alu_out_q[1:0])
                2'b00: if (!unsigned_flag_q) dataout = {{24{drdata[7]}},  drdata[7:0]};   else dataout = {24'd0, drdata[7:0]};
                2'b01: if (!unsigned_flag_q) dataout = {{24{drdata[15]}}, drdata[15:8]};  else dataout = {24'd0, drdata[15:8]};
                2'b10: if (!unsigned_flag_q) dataout = {{24{drdata[23]}}, drdata[23:16]}; else dataout = {24'd0, drdata[23:16]};
                2'b11: if (!unsigned_flag_q) dataout = {{24{drdata[31]}}, drdata[31:24]}; else dataout = {24'd0, drdata[31:24]};
            endcase
        2'b01:
        // Halfword or 16-bit
            case (alu_out_q[1:0])
                2'b00: if (!unsigned_flag_q) dataout = {{16{drdata[15]}}, drdata[15:0]}; else dataout = {16'd0, drdata[15:0]};
                2'b01: if (!unsigned_flag_q) dataout = {{16{drdata[23]}}, drdata[23:8]}; else dataout = {16'd0, drdata[23:8]};
                2'b10: if (!unsigned_flag_q) dataout = {{16{drdata[31]}}, drdata[31:16]}; else dataout = {16'd0, drdata[31:16]};
                default: dataout = 32'd0;
            endcase
        2'b10:
        // Word or 32-bit
            dataout = drdata;
        default:
            dataout = 32'd0;
    endcase
end
 
ila_0 ila
(
    .clk(CLK100),                   // input wire clk
    .probe0(iaddrcount),            // input wire [31:0]  probe0
    .probe1(irdata),                // input wire [31:0]  probe1
    .probe2(alu_out),               // input wire [31:0]  probe2
    .probe3(rs2),                   // input wire [31:0]  probe3
    .probe4(width),                 // input wire [1:0]   probe4
    .probe5(unsigned_flag),         // input wire [0:0]   probe5
    .probe6(we),                    // input wire [0:0]   probe6
    .probe7(dwdata),                // input wire [31:0]  probe7
    .probe8(be),                    // input wire [3:0]   probe8
    .probe9(drdata),                // input wire [31:0]  probe9
    .probe10(dataout)               // input wire [31:0]  probe10
);
 
endmodule
