class test #(parameter int DATA_WIDTH = 8);

    environment #(DATA_WIDTH) env;


    function new(virtual fifo_if#(DATA_WIDTH).DRV_MP drv_vif, 
                 virtual fifo_if#(DATA_WIDTH).MON_MP mon_vif);
        env = new(drv_vif, mon_vif);
    endfunction


    task run();
        
        env.run();
    endtask

endclass
