`include "uvm_macros.svh"
import uvm_pkg::*;
import fifo_pkg::*;

module tb_top_test;

  // 1. Clock and Reset Generation
  logic clk = 0;
  logic rst_n = 1;
  always #5 clk = ~clk;

  fifo_if vif(clk, rst_n);

  // 3. Verification Test Class
  class sanity_test extends uvm_test;
    `uvm_component_utils(sanity_test)

    fifo_sequencer seqr;
    fifo_driver    drv;
    fifo_monitor   mon;

    function new(string name = "sanity_test", uvm_component parent = null);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);

      // Create UVM components
      seqr = fifo_sequencer::type_id::create("seqr", this);
      drv  = fifo_driver::type_id::create("drv", this);
      mon  = fifo_monitor::type_id::create("mon", this);

      // Retrieve interface from config_db
      if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", drv.vif))

        `uvm_fatal("TEST", "Failed to get virtual interface for driver")

      if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", mon.vif))
      
        `uvm_fatal("TEST", "Failed to get virtual interface for monitor")
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      // Connect Driver to Sequencer
      drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction

    task run_phase(uvm_phase phase);
      fifo_sequence seq;

      phase.raise_objection(this);

      seq = fifo_sequence::type_id::create("seq");
      `uvm_info("TEST", "--- Starting FIFO Sequence ---", UVM_LOW)
      seq.start(seqr);

      #50; // Allow time for remaining monitor transactions to settle
      `uvm_info("TEST", "--- FIFO Sequence Completed ---", UVM_LOW)

      phase.drop_objection(this);
    endtask
  endclass

  // 4. Testbench Top Initial Block
  initial begin
    // Store virtual interface into UVM Config Database
    uvm_config_db#(virtual fifo_if)::set(null, "*", "vif", vif);

    // Run the UVM Test
    run_test("sanity_test");
  end

endmodule