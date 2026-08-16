class environment #(parameter DATA_WIDTH = 8);

    generator  #(DATA_WIDTH) gen;
    driver     #(DATA_WIDTH) drv;
    monitor    #(DATA_WIDTH) mon;
    scoreboard #(DATA_WIDTH) scb;

    mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv;
    mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb;

    event gen_done_event;


    function new(
        virtual fifo_if.DRV_MP drv_vif,
        virtual fifo_if.MON_MP mon_vif
    );

        gen2drv = new();
        mon2scb = new();

        gen = new(gen2drv, gen_done_event, 10);
        drv = new(drv_vif, gen2drv);
        mon = new(mon_vif, mon2scb);

        scb = new(mon2scb);

    endfunction


    task run();

        fork

            gen.run();
            drv.run();
            mon.run();
            scb.run();

        join_none


        wait(gen_done_event.triggered);


        #100;

        $display("======================================");
        $display("        ENGR ABID HUSSAIN CONGRATULATIONS YOUR TEST COMPLETED");
        $display("======================================");

        $finish;

    endtask

endclass
