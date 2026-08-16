class environment #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
);

    generator  #(DATA_WIDTH)        gen;
    driver     #(DATA_WIDTH, DEPTH) drv;
    monitor    #(DATA_WIDTH, DEPTH) mon;
    scoreboard #(DATA_WIDTH, DEPTH) scb;




    // Mailboxes for Inter-Component Communication
    mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv;
    mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb;




    event gen_done_event;



    // Virtual Interface Handles

    virtual fifo_if #(DATA_WIDTH, DEPTH).DRV_MP drv_vif;
    virtual fifo_if #(DATA_WIDTH, DEPTH).MON_MP mon_vif;


    function new(
        virtual fifo_if #(DATA_WIDTH, DEPTH).DRV_MP drv_vif,
        virtual fifo_if #(DATA_WIDTH, DEPTH).MON_MP mon_vif
    );
        this.drv_vif = drv_vif;
        this.mon_vif = mon_vif;



        // I have Instantiated the Mailboxes
        gen2drv = new();
        mon2scb = new();

        // I Have Instantiate Components

        gen = new(gen2drv, gen_done_event, 50); 
        drv = new(this.drv_vif, gen2drv);
        mon = new(this.mon_vif, mon2scb);
        scb = new(mon2scb);


    endfunction



    task run();


        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_none

        @(gen_done_event);

        // time for inflaying transaction: 
        #100;

        $display("\n=======================================================================");
        $display("   ENGR ABID HUSSAIN CONGRATULATIONS YOUR TEST COMPLETED SUCCESSFULLY!");
        $display("=======================================================================\n");

        $finish;
    endtask

endclass