
class generator # (parameter DATA_WIDTH = 8);

mailbox # (fifo_transaction # (DATA_WIDTH)) gen2drv;



event gen_done_event;

int num_transactions = 50;



function new ( mailbox # (fifo_transaction # (DATA_WIDTH))gen2drv, event gen_done_event,int num_transactions);


this.gen2drv = gen2drv;

this.gen_done_event = gen_done_event;

this.num_transactions = num_transactions;


endfunction


task run ();

begin

for ( int i = 0 ; i < num_transactions; i++) begin

fifo_transaction # (DATA_WIDTH) tr;

tr = new ();


if (!tr.randomize()) begin

$display (" ERROR: Randamization Fialed ");

end

gen2drv. put(tr);


end

$display (" [GENERATOR :] Successfully Generated Transactions");

-> gen_done_event;

end
endtask

endclass




