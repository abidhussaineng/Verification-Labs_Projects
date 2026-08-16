class driver #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
);

// remember as we will be declaring all the data member that are coming from outside of the class and the create a constructor of it

    virtual fifo_if #(DATA_WIDTH, DEPTH).DRV_MP vif;


    // Mailbox handle to receive transactions from Generator

    mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv;

    fifo_transaction #(DATA_WIDTH) tr;

    int driven_count = 0;

    function new(
        virtual fifo_if #(DATA_WIDTH, DEPTH).DRV_MP vif,
        mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv
    );
        this.vif     = vif;
        this.gen2drv = gen2drv;
    endfunction

    // Reset Task: Drives initial reset sequence


    task reset();
        $display("[%0t] [DRIVER] Asserting Reset...", $time);

        @(vif.cb_drv);
        vif.cb_drv.rst_n <= 1'b0;
        vif.cb_drv.wr_en <= 1'b0;
        vif.cb_drv.rd_en <= 1'b0;
        vif.cb_drv.din   <= '0;

        repeat (1) @(vif.cb_drv);

        vif.cb_drv.rst_n <= 1'b1;


        $display("[%0t] [DRIVER] Reset Deasserted.", $time);


    endtask

    // Run Task: Main driving loop


    task run();
        reset();

        //  Drive transactions forever

        forever begin

// we will be getting the transaction from mailbox, that we have created in generator

            gen2drv.get(tr);

            // Drive inputs onto interface via clocking block

            vif.cb_drv.wr_en <= tr.wr_en;
            vif.cb_drv.rd_en <= tr.rd_en;
            vif.cb_drv.din   <= tr.din;

            // Wait 1 clock cycle for fifo to sample signals
            @(vif.cb_drv);

            vif.cb_drv.wr_en <= 1'b0;
            vif.cb_drv.rd_en <= 1'b0;
            vif.cb_drv.din   <= '0;

            driven_count++;

            tr.print("DRIVER");
            
        end
    endtask

endclass