// Data memory.  Supports reads and writes.  Data initialized to "X".  Note that this memory is little-endian:
// The value of the first double-word is Mem[0]+Mem[1]*256+Mem[2]*256*256+ ... + Mem[7]*256^7
//
// Size is the number of bytes to transfer, and memory supports any power of 2 access size up to a word.
// In RISC-V accesses are not required to be aligned, but usually should be.

`timescale 1ns/10ps
`include "macros.svh"

// How many bytes are in our memory?  Must be a power of two.
`define DATA_MEM_SIZE		128
	
module datamem (
	input logic clk_i, wr_en_i, rd_en_i,
	input logic [31:0] wr_data_i, addr_i,
	input logic [2:0] xfer_size_i,
	output logic [31:0] rd_data_o
);

	// Force %t's to print in a nice format.
	initial $timeformat(-9, 2, " ns", 10);

	// The data storage itself.
	logic [7:0] mem_r [`DATA_MEM_SIZE-1:0];
	
	// Handle the reads.
	always_comb begin
		rd_data_o = 'x;
		if (rd_en_i == 1)
			case (xfer_size_i)
				3'd1: rd_data_o = mem_r[addr_i];
				3'd2: rd_data_o = {mem_r[addr_i+1], mem_r[addr_i]};
				3'd4: rd_data_o = {mem_r[addr_i+3], mem_r[addr_i+2], mem_r[addr_i+1], mem_r[addr_i]};
				default: rd_data_o = 'x;
			endcase
	end
	
	// Handle the writes.
	always_ff @(posedge clk_i) begin
		if (wr_en_i == 1)
			case (xfer_size_i)
				3'd1: mem_r[addr_i] = wr_data_i[7:0];
				3'd2: {mem_r[addr_i+1], mem_r[addr_i]} = wr_data_i[15:0];
				3'd4: {mem_r[addr_i+3], mem_r[addr_i+2], mem_r[addr_i+1], mem_r[addr_i]} = wr_data_i;
				default: ;
			endcase
	end

	// non-synthesizable block, only included when testing is enabled
	`ifdef TESTING_NON_SYNTH
	
		// Make sure size is a power of two and reasonable.
		initial assert((`DATA_MEM_SIZE & (`DATA_MEM_SIZE-1)) == 0 && `DATA_MEM_SIZE > 8);
		
		// Make sure accesses are reasonable.
		always_ff @(posedge clk_i) begin
			if (addr_i !== 'x && (wr_en_i || rd_en_i)) begin
				assert((xfer_size_i & (xfer_size_i-1)) == 0);	// Make sure size is a power of 2.
				assert(addr_i + xfer_size_i <= `DATA_MEM_SIZE);	// Make sure in bounds.
				assert(xfer_size_i <= 4);
			end
		end

        // Expected memory contents, loaded from file
        logic [7:0] expected_mem [`DATA_MEM_SIZE:0];

        // Counter to track clock cycles
        int cycle_count = 0;
        
        // Read expected results from a macro-defined file  
        initial begin
            $readmemh({"../tests/benchmarks/results/", `BENCHMARK, "_results.txt"}, expected_mem);
        end

        always_ff @(posedge clk_i) begin
            cycle_count <= cycle_count + 1;
        end
    
		always_ff @(posedge clk_i) begin
            if (cycle_count == `SIM_CYCLES) begin
                for (int i = 0; i < `DATA_MEM_SIZE; i++) begin
                    $display("Memory %0d: Found %0d", i,  mem_r[i]);
                end
            end
        end

    	// Assertion to check memory contents after `SIM_CYCLES cycles
        always_ff @(posedge clk_i) begin
            if (cycle_count == `SIM_CYCLES && {expected_mem[3], expected_mem[2], expected_mem[1],
                expected_mem[0]} == '0) begin

                $display("Beginning testing after %0d cycles", `SIM_CYCLES);
                for (int i = 0; i < `DATA_MEM_SIZE; i++) begin
                    if (expected_mem[i+4] !== 8'hXX) // xx corresponds to unused memory
                        assert (expected_mem[i+4] == mem_r[i]) else
                            $error("Incorrect memory contents at address %0d\n Expected: %0d. Found: %0d",
							i, expected_mem[i+4], mem_r[i]);
                end

            end
        end
    `endif // TESTING_NON_SNYTH

endmodule
