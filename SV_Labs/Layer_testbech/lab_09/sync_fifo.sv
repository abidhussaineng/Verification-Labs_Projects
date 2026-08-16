`include "uvm_macros.svh"

`include "uvm_pkg"

class fifo_dirver  extends uvm_driver;

`uvm_component_utils("fifo_dirver")

function new (string name = "fifo_driver", uvm_component parent = null);

super.new(name, parent);

    ;
    
endfunction



endclass //className