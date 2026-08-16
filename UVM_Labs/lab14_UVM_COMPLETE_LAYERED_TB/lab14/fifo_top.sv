`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
import fifo_pkg::*;

module fifo_top;

  // Module-level clock and reset
  logic clk = 0;
  logic rst_n;

  // Clock generation
  always #5 clk = ~clk;

  // Reset generation
  initial begin
    rst_n = 0;
    #20;
    rst_n = 1;
  end

  fifo_if vif(clk, rst_n);

fifo dut (
    .clk      (vif.clk),
    .rst_n    (vif.rst_n),
    .data_in  (vif.data),
    .wr_en    (vif.wr_en),
    .rd_en    (vif.rd_en),
    .data_out (vif.data_out),
    .full     (vif.full),  
    .empty    (vif.empty)  
  );

  initial begin
    uvm_config_db#(virtual fifo_if)::set(null, "*", "vif", vif);
    run_test("fifo_test");
  end

endmodule