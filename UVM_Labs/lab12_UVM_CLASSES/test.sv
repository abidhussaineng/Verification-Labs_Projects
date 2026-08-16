package hello_pkg;

`include "uvm_macros.svh"
import uvm_pkg::*;


class hello_test extends uvm_test;

`uvm_component_utils(hello_test)

function new (string name, uvm_component parent);

super.new (name, parent);

endfunction


//BUILD PHASES (Functions as Zero Simulation Time 


// build phase 

virtual function void build_phase (uvm_phase phase);

    super.build_phase(phase);

    `uvm_info ("PHASE", "Executing build_phase", UVM_LOW)

endfunction



// connect phase 

virtual function void connect_phase (uvm_phase phase);

    super.connect_phase(phase);

    `uvm_info ("PHASE", "Executing connect_phase", UVM_LOW)

endfunction


//  end_of_elaboration_phase


virtual function void end_of_elaboration_phase (uvm_phase phase);

    super.end_of_elaboration_phase(phase);

    `uvm_info ("PHASE", "Executing end_of_elaboration_phase", UVM_LOW)

endfunction


// start_of_simulation_phase

virtual function void start_of_simulation_phase (uvm_phase phase);

    super.start_of_simulation_phase(phase);

    `uvm_info ("PHASE", "Executing start_of_simulation_phase", UVM_LOW)

endfunction




// RUN PHASE Task will Consumes Simulation Time

  virtual task run_phase(uvm_phase phase);

phase.raise_objection(this);

    `uvm_info("PHASE", "Executing run_phase (Hello World!)", UVM_LOW)

  #10; 
phase.drop_objection(this);

    endtask

     // CLEANUP PHASES Functions Zero Simulation Time

    virtual function void extract_phase(uvm_phase phase);

      super.extract_phase(phase);

      `uvm_info("PHASE", "Executing extract_phase", UVM_LOW)

    endfunction

    virtual function void check_phase(uvm_phase phase);

      super.check_phase(phase);

      `uvm_info("PHASE", "Executing check_phase", UVM_LOW)

    endfunction



    virtual function void report_phase(uvm_phase phase);

      super.report_phase(phase);

      `uvm_info("PHASE", "Executing report_phase", UVM_LOW)
    endfunction



    virtual function void final_phase(uvm_phase phase);

      super.final_phase(phase);

      `uvm_info("PHASE", "Executing final_phase", UVM_LOW)

    endfunction 


endclass 


endpackage 