class environment #(parameter DATA_WIDTH = 32);

    generator  #(DATA_WIDTH) gen;
    driver     #(DATA_WIDTH) drv;
    monitor    #(DATA_WIDTH) mon;
    scoreboard #(DATA_WIDTH) scb;



    mailbox #(slave_transaction #(DATA_WIDTH)) gen2drv;
    mailbox #(slave_transaction #(DATA_WIDTH)) mon2scb;
    event gen_done_event;




    virtual dut_if.driver_mp  drv_vif;
    virtual dut_if.monitor_mp mon_vif;

    int num_transactions;

    function new(
        virtual dut_if.driver_mp  drv_vif,
        virtual dut_if.monitor_mp mon_vif,
        int num_transactions = 255
    );
        this.drv_vif          = drv_vif;
        this.mon_vif          = mon_vif;
        this.num_transactions = num_transactions;

        gen2drv = new();
        mon2scb = new();

        gen = new(gen2drv, gen_done_event, num_transactions);
        drv = new(drv_vif, gen2drv);
        mon = new(mon_vif, mon2scb);
        scb = new(mon2scb);
    endfunction
task run();

    $display("\n==================================================");
    $display("[%0t] [ENVIRONMENT] Starting APB Verification Testbench", $time);
    $display("==================================================\n");

    fork
        gen.run();
        drv.run();
        mon.run();
        scb.run();
    join_none

    wait(mon.mon_count == num_transactions);

    repeat (2) @(drv_vif.driver_cb);

    $display("\n==================================================");
    $display("[%0t] [ENVIRONMENT] Test Complete Summary:", $time);
    $display("Total Monitored Transactions : %0d", mon.mon_count);
    $display("Scoreboard Passed Checks     : %0d", scb.pass_count);
    $display("Scoreboard Failed Checks     : %0d", scb.fail_count);
    $display("==================================================\n");

    $finish;
endtask

endclass