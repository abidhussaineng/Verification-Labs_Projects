`include "uvm_macros.svh"

class fifo_sequence extends uvm_sequence #(fifo_item);

  `uvm_object_utils(fifo_sequence)

  function new(string name = "fifo_sequence");
    super.new(name);
  endfunction

  virtual task body();
    fifo_item req;

    repeat (10) begin

      req = fifo_item::type_id::create("req");

      start_item(req);

      if (!req.randomize()) begin
        `uvm_error("SEQ", "Randomization failed!")
      end

      finish_item(req);
    end
  endtask

endclass