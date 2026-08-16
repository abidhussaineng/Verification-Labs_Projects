`include "uvm_macros.svh"

class fifo_sequence extends uvm_sequence #(fifo_item);

  `uvm_object_utils(fifo_sequence)

  function new(string name = "fifo_sequence");
    super.new(name);
  endfunction

  virtual task body();
    fifo_item req;
    int current_depth = 0; 

    repeat (10) begin
      req = fifo_item::type_id::create("req");

      start_item(req);

      if (!req.randomize() with {
        wr_en dist { 1 := 50, 0 := 50 };
        rd_en dist { 1 := 50, 0 := 50 };
        !(wr_en && rd_en);
        
        // as my fifo show underflow as the FIFO is empty, and reads value to avoid it I am constrainig it 
        (current_depth == 0) -> (rd_en == 0);
      }) 

      begin
        `uvm_error("SEQ", "Randomization failed!")
      end

      if (req.wr_en && !req.rd_en) 
      begin
        current_depth++;
      end 
      else if (!req.wr_en && req.rd_en) 
      begin
        if (current_depth > 0) current_depth--;
      end

      finish_item(req);
    end
  endtask

endclass