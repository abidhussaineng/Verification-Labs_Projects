`include "uvm_macros.svh"


class fifo_driver extends uvm_driver #(fifo_item);

  virtual fifo_if vif;

  `uvm_component_utils(fifo_driver)

  function new(string name = "fifo_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", vif))

      `uvm_fatal("DRV", "Could not get virtual interface handle 'vif'")

  endfunction



virtual task run_phase(uvm_phase phase);
  fifo_item req;

  vif.wr_en <= 1'b0;
  vif.rd_en <= 1'b0;
  vif.data  <= '0;

  forever begin
    
    seq_item_port.get_next_item(req);

    @(negedge vif.clk);

    vif.wr_en <= req.wr_en;
    vif.rd_en <= req.rd_en;
    vif.data  <= req.data;

    `uvm_info(get_type_name(), $sformatf("Driving item: wr_en=%0b, rd_en=%0b, data=0x%0h", 
              req.wr_en, req.rd_en, req.data), UVM_LOW)

    seq_item_port.item_done();
  end
endtask



endclass

