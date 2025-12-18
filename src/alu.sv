module alu (
    input  logic [31:0] a_i,
    input  logic [31:0] b_i,
    input  logic [3:0]  cntrl_i, //extend for slt/sltu
    output logic [31:0] data_o,
    output logic        neg_o,
    output logic        zero_o,
    output logic        overflow_o,
    output logic        co_o
);

    parameter alu_and  = 4'b0000,
			  alu_or   = 4'b0001,
			  alu_xor  = 4'b0010,
			  alu_sll  = 4'b0011,
			  alu_srl  = 4'b0100,
			  alu_sra  = 4'b0101,
			  alu_add  = 4'b0110,
			  alu_sub  = 4'b0111,
			  alu_slt  = 4'b1000,
			  alu_sltu = 4'b1001;
		  
		  
    logic [31:0] result;
    logic carry_out;
    logic overflow;
    logic [32:0] sum, diff;

    always_comb begin
        case (cntrl_i)
            alu_and: result = a_i & b_i; // AND
            alu_or: result = a_i | b_i; // OR
            alu_xor: result = a_i ^ b_i; // XOR
            alu_sll: result = a_i << b_i[4:0]; // SLL
            alu_srl: result = a_i >> b_i[4:0]; // SRL
            alu_sra: result = $signed(a_i) >>> b_i[4:0]; // SRA
            alu_add: begin // ADD
                sum = a_i + b_i;
                result = sum[31:0];
            end
            alu_sub: begin // SUB
                diff = a_i - b_i;
                result = diff[31:0];
            end
			// Add slt/sltu 
			alu_slt:  result = ($signed(a_i) < $signed(b_i)) ? 32'd1 : 32'd0;
            alu_sltu: result = (a_i < b_i) ? 32'd1 : 32'd0;
            default: result = 32'd0;
        endcase
    end

    // Assign outputs
    assign data_o = result;
    assign zero_o = (result == 0);
    assign neg_o  = result[31];

    // Carry and overflow (only valid for ADD and SUB)
    always_comb begin
        co_o = 1'b0;
        overflow_o = 1'b0;

        case (cntrl_i)
            alu_add: begin // ADD
                co_o = sum[32];
                overflow_o = (~a_i[31] & ~b_i[31] & result[31]) |
                             ( a_i[31] &  b_i[31] & ~result[31]);
            end
            alu_sub: begin // SUB
                co_o = diff[32];
                overflow_o = (~a_i[31] &  b_i[31] & result[31]) |
                             ( a_i[31] & ~b_i[31] & ~result[31]);
            end
        endcase
    end

endmodule