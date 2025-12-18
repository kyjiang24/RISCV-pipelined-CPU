module hazard_detection (

    input  logic        idex_mem_read,     // EX stage is a load instruction
    input  logic [4:0]  idex_rd,           // Destination register of EX stage

    input  logic [4:0]  ifid_rs1,         // Source reg 1 in ID stage
    input  logic [4:0]  ifid_rs2,         // Source reg 2 in ID stage
    input  logic        jump_taken,
    input  logic        idex_branch,       // EX stage is a branch instruction
    input  logic        branch_taken,      // Branch outcome from EX stage
    input  logic        branch_pred_taken, // Prediction from fetch/decode

    output logic        pc_write_en,       // Enable for PC update
    output logic        ifid_flush,        // Flush IF/ID register
    output logic        idex_flush,         // Flush ID/EX register
    output logic        exmem_flush,        // Flush EX/MEM register
    output logic        ifid_stall         // Stall ID/EX register
);

    // 1️ Load-use hazard detection
    always_comb begin
        if (idex_mem_read && (idex_rd != 5'd0) &&
            ((idex_rd == ifid_rs1) || (idex_rd == ifid_rs2))) begin
            pc_write_en  = 1'b0;  // stall, freeze PC
        end else begin
            pc_write_en  = 1'b1;  // unfreeze PC
        end
    end

    // 2️ Branch misprediction detection (we predict not taken)
    always_comb begin
        if (idex_branch && branch_taken && !branch_pred_taken) begin
          ifid_flush = 1'b1;  // flush wrong fetched instruction
          idex_flush = 1'b1;  // flush wrong decoded instruction
          exmem_flush = 1'b1; // flush wrong executed instruction
          ifid_stall = 1'b0;  // no stall needed
        end else if (jump_taken) begin
          ifid_flush = 1'b1;  // flush wrong fetched instruction
          idex_flush = 1'b1;  // flush wrong decoded instruction
          exmem_flush = 1'b0; 
          ifid_stall = 1'b0;  // no stall needed
        end else if (idex_mem_read && (idex_rd != 5'd0) &&
            ((idex_rd == ifid_rs1) || (idex_rd == ifid_rs2))) begin
              ifid_flush = 1'b0;  // flush wrong fetched instruction
              idex_flush = 1'b1;  // flush wrong decoded instruction
              exmem_flush = 1'b0;
              ifid_stall = 1'b1;  // stall needed
        end else begin
          ifid_flush = 1'b0;  // no flush needed
          idex_flush = 1'b0;  // no flush needed
          exmem_flush = 1'b0; // no flush needed
          ifid_stall = 1'b0;  // no stall needed
        end
    end

endmodule
