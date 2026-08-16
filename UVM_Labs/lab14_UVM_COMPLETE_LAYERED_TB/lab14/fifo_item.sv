`include "uvm_macros.svh"

class fifo_item extends uvm_sequence_item;
  `uvm_object_utils(fifo_item)

  rand bit [31:0] data;   
  rand bit        wr_en;
  rand bit        rd_en;

    bit [31:0] data_out; 
    bit        full;
    bit        empty;

  function new(string name = "fifo_item");
    super.new(name);
  endfunction



constraint no_simultaneous_wr { ! (wr_en && rd_en); } 


endclass