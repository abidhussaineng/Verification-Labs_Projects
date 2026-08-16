`include "uvm_macros.svh"

class fifo_test extends uvm_test;

  `uvm_component_utils(fifo_test)

  fifo_agent agent;

  function new(string name = "fifo_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent = fifo_agent::type_id::create("agent", this);
  endfunction

  task run_phase(uvm_phase phase);
    fifo_sequence seq;

    phase.raise_objection(this);

    seq = fifo_sequence::type_id::create("seq");
    seq.start(agent.seqr);

    #20;
    phase.drop_objection(this);
  endtask

endclass