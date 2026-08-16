`timescale 1ns/1ps
interface fifo_if(input logic clk, input logic rst_n);

  logic        wr_en;
  logic        rd_en;
  logic [31:0] data;
  logic        full;
  logic        empty;

endinterface : fifo_if