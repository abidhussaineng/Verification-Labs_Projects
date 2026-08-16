class generator #(parameter DATA_WIDTH = 8);

    mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv;
    event gen_done_event;
    int num_transactions;

    // Constructor: Receives handles from the Environment
    function new(
        mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv, event gen_done_event, int num_transactions);
        this.gen2drv          = gen2drv;
        this.gen_done_event   = gen_done_event;
        this.num_transactions = num_transactions;
    endfunction

    //  Run Task: Generates, randomizes, and sends transactions

    task run();

        $display("[%0t] [GENERATOR] Starting generation of %0d transactions...", $time, num_transactions);

        for (int i = 0; i < num_transactions; i++) begin

            fifo_transaction #(DATA_WIDTH) tr = new();


            if (!tr.randomize()) begin
                $error("[%0t] [GENERATOR] Transaction Randomization Failed!", $time);
            end

            gen2drv.put(tr);
        end

        $display("[%0t] [GENERATOR] Finished generating %0d transactions.", $time, num_transactions);

        -> gen_done_event;
    endtask

endclass