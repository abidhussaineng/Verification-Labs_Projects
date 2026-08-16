package fifo_pkg;

  `include "uvm_macros.svh"
   import uvm_pkg::*;

  `include "fifo_item.sv"
  `include "fifo_sequencer.sv"
  `include "fifo_sequence.sv"
  `include "fifo_driver.sv"
  `include "fifo_monitor.sv"
  `include "fifo_agent.sv"
  `include "fifo_scoreboard.sv"
  `include "fifo_env.sv"
 `include "fifo_test.sv"


endpackage : fifo_pkg