class monitor #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
);

    virtual fifo_if #(DATA_WIDTH, DEPTH).MON_MP vif;

    // Mailbox to send sampled transactions to Scoreboard
    mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb;

    int mon_count = 0;


    function new(
        virtual fifo_if #(DATA_WIDTH, DEPTH).MON_MP vif,
        mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb
    );
        this.vif     = vif;
        this.mon2scb = mon2scb;
    endfunction

    task run();
        forever begin

            @(vif.cb_mon);
            #0;

            if (vif.cb_mon.rst_n && (vif.cb_mon.wr_en || vif.cb_mon.rd_en)) begin
                
                fifo_transaction #(DATA_WIDTH) tr = new();

                tr.wr_en     = vif.cb_mon.wr_en;
                tr.rd_en     = vif.cb_mon.rd_en;
                tr.din       = vif.cb_mon.din;
                tr.full      = vif.cb_mon.full;
                tr.empty     = vif.cb_mon.empty;
                tr.overflow  = vif.cb_mon.overflow;
                tr.underflow = vif.cb_mon.underflow;
                tr.count     = vif.cb_mon.count;


                    @(vif.cb_mon); 

                    tr.dout = vif.cb_mon.dout;
                    

                // we are Sending  sampled transaction To Scoreboard


                mon2scb.put(tr);
                mon_count++;
                
                tr.print("MONITOR");
            end
        end
    endtask

endclass