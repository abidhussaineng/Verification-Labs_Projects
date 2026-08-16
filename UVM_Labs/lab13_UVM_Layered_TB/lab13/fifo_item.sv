`include "uvm_macros.svh"

class fifo_item extends uvm_sequence_item;

rand bit [31:0] data;
rand bit wr_en, rd_en;

bit full, empty;


`uvm_object_utils_begin(fifo_item)

  `uvm_field_int(data,  UVM_ALL_ON)
  `uvm_field_int(wr_en, UVM_ALL_ON)
  `uvm_field_int(rd_en, UVM_ALL_ON)
  
`uvm_object_utils_end

function new (string name = "fifo_item");
  
  super.new(name);
  
endfunction


constraint no_simultaneous_wr { ! (wr_en && rd_en); } 


endclass