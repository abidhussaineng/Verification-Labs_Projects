class monitor #(parameter DATA_WIDTH = 8);

    virtual fifo_if.MON_MP vif;
    mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb;
    int mon_count = 0;

    function new( virtual fifo_if.MON_MP vif,mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb );
        this.vif = vif;
        this.mon2scb = mon2scb;
    endfunction

    task run();
        forever begin
            @(vif.cb_mon);
		#0;

            if (vif.cb_mon.rst_n) begin
                

                fork
                    begin

                        fifo_transaction #(DATA_WIDTH) tr = new();

                        tr.wr_en = vif.cb_mon.wr_en;
                        tr.rd_en = vif.cb_mon.rd_en;
                        tr.din = vif.cb_mon.din;
                        tr.full  = vif.cb_mon.full;
                        tr.empty = vif.cb_mon.empty;
                        tr.overflow  = vif.cb_mon.overflow;
                        tr.underflow = vif.cb_mon.underflow;

                        if (tr.rd_en) begin
                            @(vif.cb_mon); 
                        end

                        tr.dout = vif.cb_mon.dout;
                        
                        mon2scb.put(tr);
                        mon_count++;
                        tr.print("MONITOR");
                    end
                join_none

            end
        end
    endtask

endclass
