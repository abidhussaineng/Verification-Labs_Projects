`timescale 1ns/1ps

interface fifo_if (input logic clk, input logic rst_n);
  logic [31:0] data;     
  logic [31:0] data_out; 
  logic        wr_en;
  logic        rd_en;
  logic        full;
  logic        empty;
endinterface