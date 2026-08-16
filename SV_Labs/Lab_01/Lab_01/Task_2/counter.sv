module counter(
input logic [4:0] data,
input logic load, enable, clk, rst_,
output logic [4:0] count;
)
  timeunit 1ns;
  timeprecision 1ps;

  always_ff @(posedge clk or posedge rst_) begin
    if (!rst_)
      count = 5'h0;
    else if (enable)
      count <= data;
    else if (load)
      count++;
  end
endmodule
