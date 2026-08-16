class test #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
);



    environment #(DATA_WIDTH, DEPTH) env;


    function new(
        virtual fifo_if #(DATA_WIDTH, DEPTH).DRV_MP drv_vif,
        virtual fifo_if #(DATA_WIDTH, DEPTH).MON_MP mon_vif
    );

        env = new(drv_vif, mon_vif);
        
    endfunction

    // Run Task

    task run();

        $display("[%0t] [TEST] Starting Test Execution...", $time);

        env.run();
    endtask

endclass