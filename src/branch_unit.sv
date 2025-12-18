// ======================================
// branch_unit.sv - General RISC-V Branch Comparison Logic
// Supports BEQ, BNE, BLT, BGE, BLTU, BGEU
// ======================================

module branch_unit (
    input  logic [2:0]  branch_type,   // funct3 field from instruction
    input  logic [31:0] pc,     // current PC value
    input  logic [31:0] rs1_data,
    input  logic [31:0] rs2_data,
    input  logic [31:0] imm, // immediate value for branch target calculation
    input  logic        branch_en,

    output logic        branch_taken,
    output logic [31:0] branch_target
);

    always_comb begin
        if(branch_en) begin
            unique case (branch_type)
            3'b000: branch_taken = (rs1_data == rs2_data);               // BEQ
            3'b001: branch_taken = (rs1_data != rs2_data);               // BNE
            3'b100: branch_taken = ($signed(rs1_data) <  $signed(rs2_data)); // BLT
            3'b101: branch_taken = ($signed(rs1_data) >= $signed(rs2_data)); // BGE
            3'b110: branch_taken = (rs1_data <  rs2_data);              // BLTU
            3'b111: branch_taken = (rs1_data >= rs2_data);              // BGEU
            default: branch_taken = 1'b0; // not a valid branch type
        endcase
        end else begin
            branch_taken = 1'b0; // Default to taken
        end
        
    end

    // Calculate branch target address
    assign branch_target = pc + imm; // PC + immediate value (data2)

endmodule