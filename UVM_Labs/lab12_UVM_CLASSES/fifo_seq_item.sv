`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_item extends uvm_sequence_item;

  rand bit [31:0] data;
  rand bit        wr_en;
  rand bit        rd_en;

  bit             full;
  bit             empty;


  `uvm_object_utils(fifo_item)

  function new(string name = "fifo_item");
    super.new(name);
  endfunction


  // Prevent simultaneous read and write operations in a single cycle
  constraint no_simultaneous_rw {
    !(wr_en && rd_en);
  }

endclass