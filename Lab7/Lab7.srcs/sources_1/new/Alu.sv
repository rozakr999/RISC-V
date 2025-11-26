 
module ALU(

 input [31:0] pc_in,
 input [31:0] iw_in,
 input [31:0] rs1_data_in,
 input [31:0] rs2_data_in,

 // to mem
 output reg [31:0] alu_out

);


logic [6:0] opcode;
logic [2:0] funct3; 
logic [6:0] funct7;
logic [4:0] shamt;
logic [31:0] imm;


assign opcode = iw_in [6:0];
assign shamt = iw_in[24:20];
assign funct3 = iw_in[14:12];
assign funct7 = iw_in[31:25];



always_comb
begin
imm = 32'd0;
case (opcode)
    7'b0110011: // R type
        case (funct3)
            3'b000: 
            case (funct7)
                7'b0000000: // add
                    alu_out = rs1_data_in + rs2_data_in;
                7'b0100000: // sub
                    alu_out = rs1_data_in - rs2_data_in;
                default:
                    alu_out = 0;
            endcase
            3'b001: // sll
                alu_out = rs1_data_in << rs2_data_in[4:0];
             3'b010: // slt
                alu_out = ($signed(rs1_data_in) < $signed(rs2_data_in)) ? 1 : 0;   
            3'b011: // sltu
                alu_out = (rs1_data_in < rs2_data_in) ? 1 : 0;
            3'b100: // xor
                alu_out = rs1_data_in ^ rs2_data_in;
            3'b101: 
            case (funct7)
                7'b0000000: // srl
                    alu_out = rs1_data_in >> rs2_data_in[4:0];
                7'b0100000: // sra
                    alu_out = (rs1_data_in) >>> rs2_data_in[4:0];
                default:
                    alu_out = 0;
            endcase
            3'b110: // or
                alu_out = rs1_data_in | rs2_data_in;
            3'b111: // and
                alu_out = rs1_data_in & rs2_data_in;

            default:
                alu_out = 0;
        endcase
    7'b1100111: //opcode // I type load //JALR
    //pc ← rs1+signex(i[11:0]) (zero lsb)
       begin 
        imm = {20'b0, iw_in[31:20]};
        // alu_out = rs1_data_in + {{20{imm[11]}}, imm[11:0]};
        alu_out = pc_in + 32'd4;
        end

     7'b0000011: //opcode // LB, LH, LW, LBU, LHU
     begin 
        imm = {20'b0, iw_in[31:20]};
        alu_out = rs1_data_in + {{20{imm[11]}}, imm[11:0]};
        
    //case (funct3)
        // 3'b000: // LB
        //     alu_out = rs1_data_in + {{20{iw_[11]}}, imm[11:0]};
        // 3'b001: // LH
        //     alu_out = rs1_data_in + {{20{iw_[11]}}, imm[11:0]};
        // 3'b010: // LW
        //     alu_out = rs1_data_in + {{20{iw_[11]}}, imm[11:0]};
        // 3'b100: // LBU
        //     alu_out = rs1_data_in + {{20{iw_[11]}}, imm[11:0]};
        // 3'b101: // LHU
        //     alu_out = rs1_data_in + {{20{iw_[11]}}, imm[11:0]};

   // endcase
     end

     7'b0010011: //opcode // I type //ADDI, SLTI, SLTIU, XORI, ORI, ANDI<3
     begin
     imm = {20'b0, iw_in[31:20]};
     
     case (funct3)
        3'b000: // ADDI
            alu_out = rs1_data_in + {{20{imm[11]}}, imm[11:0]};
        3'b010: // SLTI
            alu_out = ($signed(rs1_data_in) < $signed({{20{imm[11]}}, imm[11:0]})) ? 1 : 0;
        3'b011: // SLTIU
            alu_out = (rs1_data_in < {{20{imm[11]}}, imm[11:0]}) ? 1 : 0;
        3'b100: // XORI
            alu_out = rs1_data_in ^ {{20{imm[11]}}, imm[11:0]};
        3'b110: // ORI
            alu_out = rs1_data_in | {{20{imm[11]}}, imm[11:0]};
        3'b111: // ANDI
            alu_out = rs1_data_in & {{20{imm[11]}}, imm[11:0]};

        3'b001: // SLLI
            alu_out = rs1_data_in << shamt;
        3'b101: 
        case (funct7)
            7'b0000000: // SRLI
                alu_out = rs1_data_in >> shamt;
            7'b0100000: // SRAI
                alu_out = (rs1_data_in) >>> shamt;
            default:
                alu_out = 0;
        endcase
        default:
            alu_out = 0;
        endcase

        end
        7'b0100011 : //opcode // S type //SB, SH, SW
       begin
        imm = {20'b0, iw_in[31:25], iw_in[11:7]};
        alu_out = rs1_data_in + {{20{imm[11]}}, imm[11:0]};

        end

        7'b0110111: // LUI
        begin
        imm = {iw_in[31:12], 12'b0};
        alu_out = imm;
        end

        7'b0010111: // AUIPC
        begin
        imm = {iw_in[31:12], 12'b0};
        alu_out = pc_in + imm;
        end
        
    7'b1101111: // jal // J type
        begin
        imm = {11'b0, iw_in[31], iw_in[19:12], iw_in[20], iw_in[30:21],1'b0};
        // alu_out = pc_in + (2* {{12{imm[20]}}, imm[20:1]});
        alu_out = pc_in + 32'd4;
        end
    default:
        alu_out = 0;
endcase
end

endmodule

   
       
    