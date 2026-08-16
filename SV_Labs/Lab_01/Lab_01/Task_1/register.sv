module register (
input logic [7:0] data,
input logic enable, clk, rst_,
output logic [7:0] out
);
  timeunit 1ns;
  timeprecision 1ps;

  always_ff @ (posedge clk or negedge rst_) begin
    if(!rst_) 
       out <= 8'h00;
    else if (enable)
       out <= data;
  end
endmodule

