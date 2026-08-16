class monitor #(parameter DATA_WIDTH = 32);


    // Virtual interface handle using your APB monitor modport
    virtual dut_if.monitor_mp vif;

    // Mailbox to send sampled transactions to Scoreboard
    mailbox #(slave_transaction #(DATA_WIDTH)) mon2scb;

    int mon_count = 0;


    function new(
        virtual dut_if.monitor_mp vif,
        mailbox #(slave_transaction #(DATA_WIDTH)) mon2scb
    );
        this.vif     = vif;
        this.mon2scb = mon2scb;
    endfunction


    task run();
        $display("[%0t] [MONITOR] Starting APB Monitor...", $time);

        forever begin
            @(vif.monitor_cb);

            // we are Checking  if active-high reset condition is valid AND a transaction completes
            // APB transfer completes when PSEL = 1, PENABLE = 1, and PREADY = 1

            if (vif.monitor_cb.rst_n && vif.monitor_cb.psel &&  vif.monitor_cb.penable && vif.monitor_cb.pready) 
                begin

                slave_transaction #(DATA_WIDTH) tr = new();

                tr.paddr  = vif.monitor_cb.paddr;
                tr.pwrite = vif.monitor_cb.pwrite;
                tr.pwdata = vif.monitor_cb.pwdata;
                tr.prdata = vif.monitor_cb.prdata;

                mon_count++;

                tr.display("MONITOR");

                mon2scb.put(tr);
            end
        end
    endtask

endclass