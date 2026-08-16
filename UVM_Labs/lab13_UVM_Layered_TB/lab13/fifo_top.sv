`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
import fifo_pkg::*;

module fifo_top;

  logic clk = 0;
  logic rst_n = 1;
  always #5 clk = ~clk;

  fifo_if vif(clk, rst_n);

  initial begin
    uvm_config_db#(virtual fifo_if)::set(null, "*", "vif", vif);
    run_test("fifo_test");
  end

endmodule