`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(fifo_scoreboard)

  uvm_analysis_imp #(fifo_item, fifo_scoreboard) sb_ap;

  bit [31:0] ref_queue[$];

  function new(string name = "fifo_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_ap = new("sb_ap", this);
    `uvm_info("SCB_INIT", "Scoreboard build_phase executed successfully!", UVM_LOW)
  endfunction

  function void write(fifo_item tr);
    bit [31:0] expected_data;

    if (tr.wr_en) begin
      ref_queue.push_back(tr.data);
      `uvm_info("SCB_WRITE", $sformatf("Saved to Reference Queue: 0x%0h | Items in queue: %0d", tr.data, ref_queue.size()), UVM_LOW)
    end

    if (tr.rd_en) begin
      if (ref_queue.size() > 0) begin
        expected_data = ref_queue.pop_front();

        if (tr.data_out == expected_data) begin
          `uvm_info("SCB_PASS", $sformatf("Data Match! Expected: 0x%0h | Actual: 0x%0h", expected_data, tr.data_out), UVM_LOW)
        end else begin
          `uvm_error("SCB_FAIL", $sformatf("Mismatch! Expected: 0x%0h | Actual: 0x%0h", expected_data, tr.data_out))
        end
      end else begin
        `uvm_error("SCB_UNDERFLOW", "DUT performed a read, but the Scoreboard queue is empty!")
      end
    end
  endfunction

endclass