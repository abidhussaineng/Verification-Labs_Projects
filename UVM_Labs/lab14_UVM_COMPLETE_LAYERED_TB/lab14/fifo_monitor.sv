`include "uvm_macros.svh"

class fifo_monitor extends uvm_monitor;

  `uvm_component_utils(fifo_monitor)

  virtual fifo_if vif;
  uvm_analysis_port #(fifo_item) ap;

  function new(string name = "fifo_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    ap = new("ap", this);
    
    if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", vif))

      `uvm_fatal("MON", "Could not get virtual interface handle 'vif'")

  endfunction

  virtual task run_phase(uvm_phase phase);
    fifo_item item;

    forever begin
      @(posedge vif.clk);
      #1;

      if (vif.wr_en || vif.rd_en) begin
        item = fifo_item::type_id::create("item");
        item.wr_en = vif.wr_en;
        item.rd_en = vif.rd_en;
        item.data  = vif.data;

        item.data_out = vif.data_out;
        item.full  = vif.full;
        item.empty  = vif.empty;


        `uvm_info("fifo_monitor", $sformatf("Sampled: wr_en=%0b rd_en=%0b data=0x%0h full=%0b empty=%0b", 
                  item.wr_en, item.rd_en, item.data, vif.full, vif.empty), UVM_LOW)
        ap.write(item);
      end
    end
  endtask

endclass