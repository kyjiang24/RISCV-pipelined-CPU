module forward_unit (
    input  logic [4:0]  idex_rs1,     
    input  logic [4:0]  idex_rs2,
    input  logic        idex_rs2_used,

    input  logic  exmem_reg_write,
    input  logic  memwb_reg_write,     
    input  logic [4:0]  exmem_rd,
    input  logic [4:0]  memwb_rd,     
    output logic [1:0]  forward_a,
    output logic [1:0]  forward_b    
);

    always_comb begin
        // Forwarding for rs1 (ALU input A)
        if (exmem_reg_write && (exmem_rd != 5'd0) && (exmem_rd == idex_rs1))
          forward_a = 2'b10; // Forward from EX/MEM stage
        else if (memwb_reg_write && (memwb_rd != 5'd0) && (memwb_rd == idex_rs1))
          forward_a = 2'b01; // Forward from MEM/WB stage
        else
          forward_a = 2'b00; // No forwarding needed for rs1
    end

    always_comb begin
        // Forwarding for rs2 (ALU input B)
        if (idex_rs2_used) begin
          if (exmem_reg_write && (exmem_rd != 5'd0) && (exmem_rd == idex_rs2))
            forward_b = 2'b10; // Forward from EX/MEM stage
          else if (memwb_reg_write && (memwb_rd != 5'd0) && (memwb_rd == idex_rs2)) 
            forward_b = 2'b01; // Forward from MEM/WB stage
          else
            forward_b = 2'b00; // No forwarding needed for rs2
        end else begin
          forward_b = 2'b00; // No forwarding needed for rs2
        end
    end

endmodule
