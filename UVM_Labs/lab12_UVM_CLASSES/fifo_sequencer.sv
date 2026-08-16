`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_seq_item extends uvm_sequence_item;

  rand bit       wr_en;
  rand bit       rd_en;
  rand bit [7:0] wdata;

  bit [7:0] rdata;
  bit       full;
  bit       empty;

  `uvm_object_utils(fifo_seq_item)


  function new(string name = "fifo_seq_item");
    super.new(name);
  endfunction

  constraint no_simultaneous_wr {
    !(wr_en && rd_en}; 
  }

endclass
