module control (
    input  logic [6:0]  opcode,
    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        branch,
    output logic        branch_predict_taken,
    output logic        jalr,
    output logic        jal,
    output logic        lui,
    output logic        auipc,
    output logic        alu_src,
    output logic [1:0]  alu_op,
    output logic        rs2_used,
    output logic        store
);

    // Define opcode parameters for readability
    typedef enum logic [6:0] {
        OPCODE_RTYPE   = 7'b0110011, // Register-register arithmetic
        OPCODE_ITYPE   = 7'b0010011, // I-type arithmetic/logic (addi, andi, etc.)
        OPCODE_LOAD    = 7'b0000011, // Loads (lw, lh, lb, etc.)
        OPCODE_STORE   = 7'b0100011, // Stores (sw, sh, sb)
        OPCODE_BRANCH  = 7'b1100011, // Branch (beq, bne, etc.)
        OPCODE_JAL     = 7'b1101111, // jal
        OPCODE_JALR    = 7'b1100111, // jalr
        OPCODE_LUI     = 7'b0110111, // Load Upper Immediate
        OPCODE_AUIPC   = 7'b0010111  // Add Upper Immediate to PC
    } opcode_t;	

    always_comb begin
        // Default values
        reg_write  = 0;
        mem_read   = 0;
        mem_write  = 0;
        branch     = 0;
        jal         = 0;
        jalr        = 0;
        alu_src    = 0;
        alu_op     = 2'b00;
        rs2_used  = 0;
        lui        = 0;
        auipc      = 0;
        branch_predict_taken = 0; // Default to not taken for branches
        store      = 0; // Default to not a store operation

        case (opcode)
            // R-type: ALU operation with two register operands
            OPCODE_RTYPE: begin
                reg_write  = 1;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 0;
                alu_op     = 2'b10;
                rs2_used  = 1; // R-type uses rs2
                store      = 0; // R-type is not a store operation
            end
            // I-type (addi, slti, etc.)
            OPCODE_ITYPE: begin
                reg_write  = 1;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0; 
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 1;
                alu_op     = 2'b11;
                rs2_used  = 0; // I-type does not use rs2
                store      = 0; // I-type is not a store operation
            end
            // Load (e.g., lw, lb, lh)
            OPCODE_LOAD: begin
                reg_write  = 1;
                mem_read   = 1;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;     
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 1;
                alu_op     = 2'b00;
                rs2_used  = 0; // Load does not use rs2
                store      = 0; // Load is not a store operation
            end
            // Store (e.g., sw, sh, sb)
            OPCODE_STORE: begin
                reg_write  = 0;
                mem_read   = 0;
                mem_write  = 1;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 1;
                alu_op     = 2'b00;
                rs2_used  = 1; // Store uses rs2
                store      = 1; // Store operation
            end
            // Branch instructions (e.g., beq, bne)
            OPCODE_BRANCH: begin
                reg_write  = 0;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 1;
                branch_predict_taken = 0; // Predict not taken for branches
                jalr       = 0;
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 0;
                alu_op     = 2'b01;
                rs2_used  = 1; // Branch uses rs2 for comparison
                store      = 0; // Branch is not a store operation
            end
            // jal
            OPCODE_JAL: begin
                reg_write  = 1;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;
                jal        = 1;
                lui        = 0;
                auipc      = 0;
                alu_src    = 1;
                alu_op     = 2'b00;
                rs2_used  = 0; // JAL does not use rs2
                store      = 0; // JAL is not a store operation
            end
            // jalr
            OPCODE_JALR: begin
                reg_write  = 1;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 1;
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 1;
                alu_op     = 2'b00;
                rs2_used  = 0; // JALR does not use rs2
                store      = 0; // JALR is not a store operation
            end
            // LUI: rd = imm << 12
            OPCODE_LUI: begin
                reg_write  = 1;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;
                jal        = 0;
                lui        = 1;      // LUI operation
                auipc      = 0;
                alu_src    = 1;      // Use imm
                alu_op     = 2'b00;  // ALU just passes imm (0 + imm)
                rs2_used  = 0; // LUI does not use rs2
                store      = 0; // LUI is not a store operation
            end
			// AUIPC: rd = PC + (imm << 12)
            OPCODE_AUIPC: begin
                reg_write  = 1;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;
                jal        = 0;
                lui        = 0;
                auipc      = 1;      // AUIPC operation
                alu_src    = 1;      // Use imm
                alu_op     = 2'b00;  // ALU does PC + imm
                rs2_used  = 0; // AUIPC does not use rs2
                store      = 0; // AUIPC is not a store operation
            end
            // default case: treat as NOP (do nothing)
            default: begin
                reg_write  = 0;
                mem_read   = 0;
                mem_write  = 0;
                branch     = 0;
                branch_predict_taken = 0;
                jalr       = 0;
                jal        = 0;
                lui        = 0;
                auipc      = 0;
                alu_src    = 0;
                alu_op     = 2'b00;
                rs2_used  = 0; // NOP does not use rs2
                store      = 0; // NOP is not a store operation
            end
        endcase

        if (opcode == OPCODE_STORE) begin
            $display("[DEBUG] Store detected! mem_write = %0d", mem_write);
        end
    end

    

endmodule
