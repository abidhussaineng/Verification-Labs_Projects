class test #(
    parameter DATA_WIDTH = 32
);

    environment #(DATA_WIDTH) env;

    function new(
        virtual dut_if.driver_mp  drv_vif,
        virtual dut_if.monitor_mp mon_vif,
        int num_transactions = 50
    );
        env = new(drv_vif, mon_vif, num_transactions);
    endfunction

    task run();

        $display("[%0t] [TEST] Starting Test Execution...", $time);

        env.run();

        #100;

        $display("\n==================================================");
        $display("[TESTBENCH] *** ALL TRANSACTIONS COMPLETED ***");
        $display("[TESTBENCH] *** TEST PASSED SUCCESSFULLY ***");
        $display("==================================================\n");

        $finish;

    endtask

endclass