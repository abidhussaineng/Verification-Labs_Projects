
import typedefs::*;

module alu ( 
	input logic clk,
	input logic [7:0] accum,
	input logic [7:0] data,
	input  opcode_t opcode, 
	output logic [7:0] out,
	output logic zero
	);


	timeunit 1ns;
	timeprecision 1ps;

always_comb begin
		

	zero = (accum == 8'd0); ;
	end

always_ff @ (negedge clk ) begin

case (opcode)

HLT: out <= accum;
SKZ: out <= accum;
ADD: out <= data + accum;
AND: out <= data & accum;
XOR: out <= data ^ accum;
LDA: out <= data;
STO: out <= accum;
JMP: out <= accum;
default:out <= accum;

 

endcase


end


endmodule
	


