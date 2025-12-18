// Instruction ROM.  Supports reads only, but is initialized based upon the file specified.
// All accesses are 32-bit.  Addresses are byte-addresses, and must be word-aligned (bottom
// two words of the address must be 0).
//
// To change the file that is loaded, edit the filename in macros:
`include "macros.svh"

`timescale 1ns/10ps

// How many bytes are in our memory?  Must be a power of two.
`define INSTRUCT_MEM_SIZE		1024
	
module instructmem (
	input logic clk_i, // Memory is combinational, but used for error-checking
	input logic [31:0] addr_i,
	output logic [31:0] inst_o
);
	
	// The data storage itself.
	logic [31:0] mem [`INSTRUCT_MEM_SIZE/4-1:0];
	
	// Load the program - change the benchmark in macros to run a different program.
	initial begin
		$readmemh({"../tests/benchmarks/", `BENCHMARK}, mem);
		$display("Running benchmark: %s", `BENCHMARK);
	end
	
	// Handle the reads.
	integer i;
	always_comb begin
		if (addr_i + 3 >= `INSTRUCT_MEM_SIZE)
			inst_o = 'x;
		else
			inst_o = mem[addr_i/4];
	end

	// non-synthesizable block, only included when testing is enabled
	`ifdef TESTING_NON_SNYTH
		// Force %t's to print in a nice format.
		initial $timeformat(-9, 2, " ns", 10);

		// Make sure size is a power of two and reasonable.
		initial assert((`INSTRUCT_MEM_SIZE & (`INSTRUCT_MEM_SIZE-1)) == 0 && `INSTRUCT_MEM_SIZE > 4);
		
		// Make sure accesses are reasonable.
		always_ff @(posedge clk_i) begin
			if (addr_i !== 'x) begin // addr_i or size could be all X's at startup, so ignore this case.
				assert(addr_i[1:0] == 0);	// Makes sure addr_i is aligned.
				assert(addr_i + 3 < `INSTRUCT_MEM_SIZE);	// Make sure addr_i in bounds.
			end
		end
	`endif // TESTING_NON_SNYTH
		
endmodule
