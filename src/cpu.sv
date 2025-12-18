/*
    Author: 

    Pipelined RISC-V CPU implementing all RV32I instruction set, excluding control
    status register and environment instructions. 

    File is organized by pipleline stage with data components and signals originating
    from each stage instantiated under the section header. 5 stage pipeline as follows:
        - instruction fetch
        - instruction decode
        - execute
        - memory access
        - writeback

    Last Modified: 
*/

// consider using a .svh file to create macros (constant parameters with symbolic names)
// .svh file extension stands for "System Verilog Header" - similar to a C/C++ .h file
`include "macros.svh"

module cpu (
    input logic clk,
    input logic reset
    );
    
	 /*
		Logic Declarations
	 */

     //input logic clk, rst; // clock and reset signals
	 
	 /* ------------------------------ IF ------------------------------ */
        
        //From pc.sv
        logic [31:0] pc; // program counter output
        logic [31:0] pc_reg;
        logic pc_write_en; // program counter write enable

        //From instructmem.sv
        logic [31:0] instruction; // instruction output from instructionmem

     /* ------------------------------ IF/ID Reg ------------------------------ */
	    logic [31:0] ifid_pc_reg; // program counter value in IF/ID register
        logic [31:0] ifid_instruction_reg; // instruction value in IF/ID register

	 /* ------------------------------ ID ------------------------------ */
        
        //From regfile.sv
        logic [31:0] id_rs1_data; // data output from register file for rs1
        logic [31:0] id_rs2_data; // data output from register file for rs2
        
        //From instruction_decoder.sv
        logic [4:0] id_rd; // destination register address
        logic [4:0] id_rs1; // source register 1 address
        logic [4:0] id_rs2; // source register 2 address
        logic [6:0] opcode; // opcode field
        logic [2:0] func3; // function 3 field
        logic [6:0] func7; // function 7 field

        //From control.sv
        logic [1:0] alu_op; // ALU operation control signal
        logic reg_write; // register write enable
        logic mem_read; // memory read enable
        logic mem_write; // memory write enable
        logic branch; // branch instruction signal
        logic branch_predict_taken; // branch prediction signal
        logic jalr; // jalr instruction signal
        logic jal; // jal instruction signal
        logic lui; // lui instruction signal
        logic auipc; // auipc instruction signal
        logic alu_srca; // ALU source signal
        logic alu_srcb; // ALU source signal
        logic rs2_used; // rs2 used signal
        logic store; // store instruction signal

        logic [31:0] id_data1; // data output from mux  for idex_data1_reg
        logic [31:0] id_data2; // data output from mux  for idex_data2_reg

        //From sign_extender.sv
        logic [31:0] imm_out; // immediate value output from sign extender

        //From hazard_detection_unit.sv
        
        logic stall; // freeze IF/ID and PC
        logic ifid_flush; // flush IF/ID register
        logic idex_flush; // flush ID/EX register
        logic exmem_flush; // flush EX/MEM register
        logic ifid_stall;

	 /* ------------------------------ ID/EX Reg------------------------------ */
        logic idex_mem_read_reg; 
        logic idex_mem_write_reg;
        logic [2:0]idex_func3_reg;
        logic [6:0]idex_func7_reg;
        logic idex_branch_reg;
        logic idex_branch_predict_taken_reg;
        logic idex_jal_reg;
        logic idex_jalr_reg;
        logic [1:0] idex_alu_op_reg;
        logic [31:0] idex_data1_reg;
        logic [31:0] idex_data2_reg;
        logic [31:0] idex_imm_reg;
        logic [31:0] idex_rs2_data_reg;
        logic [31:0] idex_pc_reg;
        logic idex_reg_write_reg;
        logic [4:0] idex_rs1_reg; // source register 1 address
        logic [4:0] idex_rs2_reg; // source register 2 address
        logic [4:0] idex_rd_reg; // destination register address
        logic idex_lui_reg;
        logic idex_rs2_used_reg; // rs2 used signal
        logic idex_store_reg; // store instruction signal
	 /* ------------------------------ EX ------------------------------ */

        //From forward_unit.sv
        logic [1:0] forward_a; // forwarding control signal for rs1
        logic [1:0] forward_b; // forwarding control signal for rs2

        //From alu_control.sv
        logic [3:0] alu_ctrl; // ALU control signal

        //From alu.sv
        logic [31:0] alu_in1; // ALU input 1 
        logic [31:0] alu_in2; // ALU input 2
        logic [31:0] alu_result; // ALU result output
        logic zero; // zero flag output from ALU
        logic neg; // negative flag output from ALU
        logic overflow; // overflow flag output from ALU
        logic co; // carry out flag output from ALU
        
        logic [31:0] alu_result_mux; // ALU result output

        logic [31:0] jump_wb;
        logic [31:0] jump_target; // jump target address
        logic jump_taken; // jump taken signal

        //From branch_unit.sv
        logic branch_taken; // branch taken signal
        logic [31:0] branch_target; // branch target address

        //For ex_xfer_size
        logic [2:0] ex_xfer_size; // transfer size for memory access

        logic [31:0] ex_rs2_data;

        /* ------------------------------ EX/MEM Reg ------------------------------ */

        logic exmem_mem_write_reg; // memory write enable in EX/MEM register
        logic exmem_mem_read_reg; // memory read enable in EX/MEM register
        logic [31:0] exmem_rs2_data_reg; // data output from register file for rs2
        logic [31:0] exmem_alu_result_reg; // ALU result in EX/MEM register
        logic exmem_j_taken_reg; // Jump taken signal in EX/MEM register
        logic [31:0] exmem_jump_wb_reg; // Jump writeback address in EX/MEM register
        logic  exmem_reg_write_reg; //From idex_reg_write_reg
        logic [4:0] exmem_rd_reg; // destination register address in EX/MEM register
        logic [2:0] exmem_xfer_size_reg; 
    
    
	 /* ------------------------------ MEM ------------------------------ */
        //From datamem.sv
        logic [2:0] xfer_size; // transfer size for memory access
        logic [31:0] mem_data; // data output from memory
        logic [31:0] mem_data_mux; // data output from memory mux
	  
     /* ------------------------------ MEM/WB Reg ------------------------------ */
        logic memwb_reg_write_reg; // register write enable for MEM/WB stage
        logic [4:0] memwb_rd_reg; // destination register address for MEM/WB stage
        logic [31:0] memwb_data_reg; // data output from MEM/WB stage

	 /* ------------------------------ WB ------------------------------ */
	 
	 /* ------------------------------ END ------------------------------ */

    /*
        Instruction Fetch Stage
        Contains program counter and instruction memory.
    */

/*
    //Mux for pc_next
    assign pc = (idex_branch_reg && branch_taken) ? branch_target : 
                  (jump_taken) ? jump_target : 
                  pc_next; // next program counter value

	program_counter program_counter (
		// TODO: connect ports
        .clk(clk),
        .rst(reset),
        .pc_write_en(pc_write_en),
        .pc(pc),
        .pc_next(pc_next)
	);
*/
    

    program_counter program_counter (
        .clk(clk),
        .rst(reset),
        .pc_write_en(pc_write_en),
        .pc_in(pc),
        .pc_out(pc_reg)
    );

    assign pc = (branch_taken) ? branch_target :
                (jump_taken) ? jump_target :
                pc_reg + 4;

    // TODO: connect ports
    instructmem im (
		.clk_i(clk)
        ,.addr_i(pc_reg)
        ,.inst_o(instruction)
	 );
	 
	always_ff @(posedge clk) begin : IFID_pipeline_register
        // TODO: create pipeline registers
        if (reset) begin
            ifid_pc_reg <= 32'b0;
            ifid_instruction_reg <= 32'b0;
        end else if (ifid_flush) begin
            ifid_pc_reg <= 32'b0;           // Flush PC register
            ifid_instruction_reg <= 32'b0; // Flush instruction register
        end else if (ifid_stall) begin
            ifid_pc_reg <= ifid_pc_reg;     // Keep PC register
            ifid_instruction_reg <= ifid_instruction_reg; // Keep instruction register
        end else begin
            ifid_pc_reg <= pc_reg;              // Update PC register
            ifid_instruction_reg <= instruction; // Update instruction register
        end
    end
	  
    /*
        Instruction Decode Stage
        Contains registerfile, sign extender, hazard detection unit, and instruction
        decoder.
    */

    regfile rf (
		// TODO: connect ports
        .clk_i(clk)
        ,.wr_en_i(memwb_reg_write_reg)
        ,.rd_addr1_i(id_rs1)  
        ,.rd_addr2_i(id_rs2)  
        ,.wr_addr_i(memwb_rd_reg)   //memwb_rd
        ,.wr_data_i(memwb_data_reg)   //memwb_data
        ,.rd_data1_o(id_rs1_data)
        ,.rd_data2_o(id_rs2_data)
	);


    instruction_decoder id (
        // TODO: connect ports
        .instr(ifid_instruction_reg)
        ,.rs1(id_rs1)
        ,.rs2(id_rs2)
        ,.rd(id_rd)
        ,.opcode(opcode)
        ,.func3(func3)
        ,.func7(func7)
	);

    control ctrl (
        .opcode(opcode)
        ,.reg_write(reg_write)
        ,.mem_read(mem_read)
        ,.mem_write(mem_write)
        ,.branch(branch)
        ,.branch_predict_taken(branch_predict_taken)
        ,.jalr(jalr)
        ,.jal(jal)
        ,.lui(lui)
        ,.auipc(auipc)
        ,.alu_src(alu_srcb)
        ,.alu_op(alu_op)
        ,.rs2_used(rs2_used)
        ,.store(store)    
    );

    sign_extender se (
        // TODO: connect ports
        .instr(ifid_instruction_reg)
        ,.imm_out(imm_out)
	);
 
    hazard_detection hazard_detector (
        // TODO: connect ports
        .idex_mem_read(idex_mem_read_reg)
        ,.idex_rd(idex_rd_reg)
        ,.ifid_rs1(id_rs1)  
        ,.ifid_rs2(id_rs2)
        ,.jump_taken(jump_taken)
        ,.idex_branch(idex_branch_reg)
        ,.branch_taken(branch_taken)
        ,.branch_pred_taken(idex_branch_predict_taken_reg)
        ,.pc_write_en(pc_write_en)
        ,.ifid_flush(ifid_flush)
        ,.idex_flush(idex_flush)
        ,.exmem_flush(exmem_flush)
        ,.ifid_stall(ifid_stall)
    );

    // MUX for ALU source 1
    assign alu_srca = (jal || auipc) ; 
    assign id_data1 = (alu_srca) ? ifid_pc_reg : id_rs1_data; // ALU source 1

    // MUX for ALU source 2
    assign id_data2 = (alu_srcb) ? imm_out : id_rs2_data; // ALU source 2

    always_ff @(posedge clk) begin : IDEX_pipeline_register
        // TODO: create pipeline registers
        if (reset) begin
            idex_mem_read_reg <= 1'b0;
            idex_mem_write_reg <= 1'b0;
            idex_func3_reg <= 3'b0;
            idex_func7_reg <= 7'b0;
            idex_branch_reg <= 1'b0;
            idex_branch_predict_taken_reg <= 1'b0;
            idex_jal_reg <= 1'b0;
            idex_jalr_reg <= 1'b0;
            idex_alu_op_reg <= 2'b0;
            idex_data1_reg <= 32'b0;
            idex_data2_reg <= 32'b0;
            idex_imm_reg <= 32'b0;
            idex_rs2_data_reg <= 32'b0;
            idex_pc_reg <= 32'b0;
            idex_reg_write_reg <= 1'b0;
            idex_rs1_reg <= 5'b0; // source register 1 address
            idex_rs2_reg <= 5'b0; // source register 2 address
            idex_rd_reg <= 5'b0; // destination register address
            idex_lui_reg <= 1'b0; // lui instruction signal
            idex_rs2_used_reg <= 1'b0; // rs2 used signal
            idex_store_reg <= 1'b0; // store instruction signal
        end else if (idex_flush) begin
            // Flush ID/EX pipeline registers
            idex_mem_read_reg <= 1'b0;
            idex_mem_write_reg <= 1'b0;
            idex_func3_reg <= 3'b0;
            idex_func7_reg <= 7'b0;
            idex_branch_reg <= 1'b0;
            idex_branch_predict_taken_reg <= 1'b0;
            idex_jal_reg <= 1'b0;
            idex_jalr_reg <= 1'b0;
            idex_alu_op_reg <= 2'b0;
            idex_data1_reg <= 32'b0;
            idex_data2_reg <= 32'b0;
            idex_imm_reg <= 32'b0;
            idex_rs2_data_reg <= 32'b0;
            idex_pc_reg <= 32'b0;
            idex_reg_write_reg <= 1'b0;
            idex_rs1_reg <= 5'b0; // source register 1 address
            idex_rs2_reg <= 5'b0; // source register 2 address
            idex_rd_reg <= 5'b0; // destination register address
            idex_lui_reg <= 1'b0; // lui instruction signal
            idex_rs2_used_reg <= 1'b0; // rs2 used signal
            idex_store_reg <= 1'b0; // store instruction signal
       // end else if (idex_stall) begin
       //     // Stall ID/EX pipeline registers
       //     idex_mem_read_reg <= idex_mem_read_reg;
       //     idex_mem_write_reg <= idex_mem_write_reg;
       //     idex_func3_reg <= idex_func3_reg;
       //     idex_func7_reg <= idex_func7_reg;
       //     idex_branch_reg <= idex_branch_reg;
       //     idex_branch_predict_taken_reg <= idex_branch_predict_taken_reg;
       //     idex_jal_reg <= idex_jal_reg;
       //     idex_jalr_reg <= idex_jalr_reg;
       //     idex_alu_op_reg <= idex_alu_op_reg;
       //     idex_data1_reg <= idex_data1_reg;
       //     idex_data2_reg <= idex_data2_reg;
       //     idex_imm_reg <= idex_imm_reg;
       //     idex_rs2_data_reg <= idex_rs2_data_reg;
       //     idex_pc_reg <= idex_pc_reg; // Keep the PC value
       //     idex_reg_write_reg <= idex_reg_write_reg; // Disable register write
       //     idex_rs1_reg <= idex_rs1_reg; // source register 1 address
       //     idex_rs2_reg <= idex_rs2_reg; // source register 2 address
       //     idex_rd_reg <= idex_rd_reg; // destination register address
       //     idex_lui_reg <= idex_lui_reg; // lui instruction signal
       //     idex_rs2_used_reg <= idex_rs2_used_reg; // rs2 used signal
       //     idex_store_reg <= idex_store_reg; // store instruction signal

        end else begin
            // Update ID/EX pipeline registers
            idex_mem_read_reg <= mem_read;
            idex_mem_write_reg <= mem_write;
            idex_func3_reg <= func3;
            idex_func7_reg <= func7;
            idex_branch_reg <= branch;
            idex_branch_predict_taken_reg <= branch_predict_taken;
            idex_jal_reg <= jal;
            idex_jalr_reg <= jalr;
            idex_alu_op_reg <= alu_op;
            idex_data1_reg <= id_data1;
            idex_data2_reg <= id_data2;
            idex_imm_reg <= imm_out;
            idex_rs2_data_reg <= id_rs2_data;
            idex_pc_reg <= ifid_pc_reg;
            idex_reg_write_reg <= reg_write;
            idex_rs1_reg <= id_rs1; // source register 1 address
            idex_rs2_reg <= id_rs2; // source register 2 address
            idex_rd_reg <= id_rd; // destination register address
            idex_lui_reg <= lui; // lui instruction signal
            idex_rs2_used_reg <= rs2_used; // rs2 used signal
            idex_store_reg <= store; // store instruction signal
        end
    end

    /*
        Execute Stage
        Contains ALU, forwarding unit, alu source muxes, zero extender, and branch detector. 
    */

    forward_unit fdu (
        // TODO: connect ports
        .idex_rs1(idex_rs1_reg)  //idex_rs1
        ,.idex_rs2(idex_rs2_reg)  //idex_rs2
        ,.idex_rs2_used(idex_rs2_used_reg)  //idex_rs2_used
        ,.exmem_reg_write(exmem_reg_write_reg)  //exmem_reg_write
        ,.memwb_reg_write(memwb_reg_write_reg)  //memwb_reg_write
        ,.exmem_rd(exmem_rd_reg)  //exmem_rd
        ,.memwb_rd(memwb_rd_reg)  //memwb_rd
        ,.forward_a(forward_a)
        ,.forward_b(forward_b)
    );

    alu_control alu_control (
        .alu_op(idex_alu_op_reg)  // idex_alu_op
        ,.funct3(idex_func3_reg)
        ,.funct7(idex_func7_reg)
        ,.alu_ctrl(alu_ctrl)
    );

    alu alu (
		// TODO: connect ports
        .a_i(alu_in1)  //muxed with idex_data1, exmem_alu_result, memwb_data, 
        ,.b_i(alu_in2)  //muxed with idex_data2, exmem_alu_result, memwb_data
        ,.cntrl_i(alu_ctrl)
        ,.data_o(alu_result)
        ,.neg_o(neg)
        ,.zero_o(zero)
        ,.overflow_o(overflow)
        ,.co_o(co)
	);

	branch_unit bdu (
        // TODO: connect ports
        .branch_type(idex_func3_reg)
        ,.pc(idex_pc_reg)
        ,.rs1_data(alu_in1)  //idex_data1   //Try Try See
        ,.rs2_data(alu_in2)  //idex_data2   //Try Try See
        ,.imm(idex_imm_reg)
        ,.branch_en(idex_branch_reg)
        ,.branch_taken(branch_taken)
        ,.branch_target(branch_target)
    );

    //Jump & alu signals
    assign jump_target = idex_jalr_reg ? (alu_result & ~32'd1) : 
                         idex_jal_reg ? (alu_result) : 
                         32'd0;

    assign jump_taken = (idex_jal_reg || idex_jalr_reg) ;

    //Try Try See
    /*assign alu_in1 = (forward_a == 2'b00) ? idex_data1_reg : 
                     (forward_a == 2'b01) ? (idex_store_reg ? memwb_rd_reg : memwb_data_reg) : 
                     (forward_a == 2'b10) ? (idex_store_reg ? exmem_rd_reg : exmem_alu_result_reg) :  
                     32'd0;*/

    assign alu_in1 = (forward_a == 2'b00) ? idex_data1_reg : 
                     (forward_a == 2'b01) ? memwb_data_reg : 
                     (forward_a == 2'b10) ? exmem_alu_result_reg :  
                     32'd0;

    assign alu_in2 = idex_store_reg ? idex_data2_reg :
                    (forward_b == 2'b00) ? idex_data2_reg :
                     (forward_b == 2'b01) ? memwb_data_reg : 
                     (forward_b == 2'b10) ? exmem_alu_result_reg :  
                     32'd0;
    assign jump_wb = jump_taken ? (idex_pc_reg + 32'd4) : 32'd0;

    assign alu_result_mux = idex_lui_reg ? idex_data2_reg : alu_result;

    assign ex_rs2_data = (idex_store_reg) ? 
                            (forward_b== 2'b01) ? memwb_data_reg : 
                                            ( (forward_b==2'b10) ? exmem_alu_result_reg : idex_rs2_data_reg ) : 
                        idex_rs2_data_reg;
	

    // For ex_xfer_size
    always_comb begin
        unique case (idex_func3_reg)
            3'b000: ex_xfer_size = 3'd1;  // byte (lb / sb)
            3'b001: ex_xfer_size = 3'd2;  // half-word (lh / sh)
            3'b010: ex_xfer_size = 3'd4;  // word (lw / sw)
            3'b100: ex_xfer_size = 3'd1;  // lbu
            3'b101: ex_xfer_size = 3'd2;  // lhu
            default: ex_xfer_size = 3'd4; // default word
        endcase
    end


	
    always_ff @(posedge clk) begin : EXMEM_pipeline_register
        // TODO: create pipeline registers
        if (reset) begin
            exmem_mem_write_reg <= 1'b0;
            exmem_mem_read_reg <= 1'b0;
            exmem_rs2_data_reg <= 32'b0;
            exmem_alu_result_reg <= 32'b0;
            exmem_j_taken_reg <= 1'b0;
            exmem_jump_wb_reg <= 32'b0;
            exmem_reg_write_reg <= 1'b0;
            exmem_rd_reg <= 5'b0;
            exmem_xfer_size_reg <= 3'b0;
        end else if (exmem_flush) begin
            exmem_mem_write_reg <= 1'b0;
            exmem_mem_read_reg <= 1'b0;
            exmem_rs2_data_reg <= 32'b0;
            exmem_alu_result_reg <= 32'b0;
            exmem_j_taken_reg <= 1'b0;
            exmem_jump_wb_reg <= 32'b0;
            exmem_reg_write_reg <= 1'b0;
            exmem_rd_reg <= 5'b0;
            exmem_xfer_size_reg <= 3'b0;
        end else begin
            exmem_mem_write_reg <= idex_mem_write_reg;
            exmem_mem_read_reg <=  idex_mem_read_reg;
            exmem_rs2_data_reg <= ex_rs2_data;
            exmem_alu_result_reg <= alu_result_mux;
            exmem_j_taken_reg <= jump_taken;
            exmem_jump_wb_reg <= jump_wb;
            exmem_reg_write_reg <= idex_reg_write_reg;
            exmem_rd_reg <= idex_rd_reg;
            exmem_xfer_size_reg <= ex_xfer_size;
        end
        
    end

    /*
        Memory Stage
        Contains data memory and selector mux for EXMEM/MEM stage (since not a direct
        pipeline output) forwarding.
    */

    // TODO: connect ports
    datamem dm (
        .clk_i(clk)
        ,.addr_i(exmem_alu_result_reg)  //exmem_alu_result
		,.wr_en_i(exmem_mem_write_reg) //exmem_mem_write
		,.rd_en_i(exmem_mem_read_reg) //exmem_mem_read
		,.wr_data_i(exmem_rs2_data_reg) //exmem_rs2_data
		,.xfer_size_i(exmem_xfer_size_reg)
		,.rd_data_o(mem_data)
	);

    // MUX for data memory output
    assign mem_data_mux = (exmem_j_taken_reg)? exmem_jump_wb_reg : 
                            (exmem_mem_read_reg) ? mem_data : exmem_alu_result_reg; // ALU result or memory data

    always_ff @(posedge clk) begin : MEMWB_pipeline_register
        // TODO: create pipeline registers
        if (reset) begin
            memwb_reg_write_reg <= 1'b0;
            memwb_rd_reg <= 5'b0; // destination register address for MEM/WB stage
            memwb_data_reg <= 32'b0; // data output from MEM/WB stage
        end else begin
            memwb_reg_write_reg <= exmem_reg_write_reg;
            memwb_rd_reg <= exmem_rd_reg; // destination register address for MEM/WB stage
            memwb_data_reg <= mem_data_mux; // data output from MEM/WB stage
        end
    end

    /*
        Writeback Stage
        Contains data memory sign extender and mem_to_reg mux. Writes to register file
        in first half of the clock cycle - meaning new data is immediately read.
    */

endmodule  // cpu
