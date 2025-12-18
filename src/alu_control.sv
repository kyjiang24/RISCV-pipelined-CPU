// ======================================
// alu_control.sv - ALU Control Logic Module 
// ======================================
module alu_control (
    input  logic [1:0]  alu_op,     // from control.sv
    input  logic [2:0]  funct3,     // bits [14:12] of instruction
    input  logic [6:0]  funct7,     // bits [31:25] of instruction
    output logic [3:0]  alu_ctrl    // 4-bit control signal to ALU
);

    // Match control values with ALU module
    typedef enum logic [3:0] {
        ALU_AND  = 4'b0000,
        ALU_OR   = 4'b0001,
        ALU_XOR  = 4'b0010,
        ALU_SLL  = 4'b0011,
        ALU_SRL  = 4'b0100,
        ALU_SRA  = 4'b0101,
        ALU_ADD  = 4'b0110,
        ALU_SUB  = 4'b0111,
        ALU_SLT  = 4'b1000,	
        ALU_SLTU = 4'b1001
    } alu_ops_t;

    always_comb begin	
        case (alu_op)
            2'b00: alu_ctrl = ALU_ADD;  // load/store, I-type
			
            2'b01: alu_ctrl = ALU_SUB;  // branch
            2'b10: begin
                // R-type
                if (alu_op == 2'b10) begin
					case (funct3)
						3'b000: alu_ctrl = (funct7 == 7'b0000000) ? 4'b0110 : // add
											 (funct7 == 7'b0100000) ? 4'b0111 : // sub
											 4'bxxxx;
						3'b111: alu_ctrl = 4'b0000; // and
						3'b110: alu_ctrl = 4'b0001; // or
						3'b100: alu_ctrl = 4'b0010; // xor
						3'b001: alu_ctrl = 4'b0011; // sll
						3'b101: alu_ctrl = (funct7 == 7'b0000000) ? 4'b0100 : // srl
										   (funct7 == 7'b0100000) ? 4'b0101 : // sra
										   4'bxxxx;
						3'b010: alu_ctrl = 4'b1000; // slt 
						3'b011: alu_ctrl = 4'b1001; // sltu 
						default: alu_ctrl = 4'bxxxx;
					endcase
				end
            end
			
			2'b11: begin
                // I-type arithmetic and shift-immediate instructions
                case (funct3)
                    3'b000: alu_ctrl = ALU_ADD; // addi
					3'b001: begin
                        if (funct7 == 7'b0000000) alu_ctrl = ALU_SLL;  // slli
                    end
					3'b010: alu_ctrl = ALU_SLT; // slti
					3'b011: alu_ctrl = ALU_SLTU;// sltiu
					3'b100: alu_ctrl = ALU_XOR; // xori
					3'b101: begin
                        if (funct7 == 7'b0000000) alu_ctrl = ALU_SRL;  // srli
                        else if (funct7 == 7'b0100000) alu_ctrl = ALU_SRA; // srai
                    end
					3'b110: alu_ctrl = ALU_OR;  // ori
					3'b111: alu_ctrl = ALU_AND; // andi
					default: alu_ctrl = ALU_ADD;
                endcase
            end
			
            default: alu_ctrl = ALU_ADD;
        endcase
		
		$display("[ALU_CTRL] alu_op = %b, funct3 = %b, funct7 = %b → alu_ctrl = %b",
              alu_op, funct3, funct7, alu_ctrl);
		
    end
	
	
endmodule