class driver #(parameter DATA_WIDTH = 8);

    virtual fifo_if.DRV_MP vif;

    int driven_count = 0;

    mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv;

    fifo_transaction #(DATA_WIDTH) tr;


    function new(
        virtual fifo_if.DRV_MP vif,
        mailbox #(fifo_transaction #(DATA_WIDTH)) gen2drv
    );

        this.vif = vif;
        this.gen2drv = gen2drv;

    endfunction



    task reset();

        @(vif.cb_drv);

        vif.cb_drv.wr_en <= '0;
        vif.cb_drv.rd_en <= '0;
        vif.cb_drv.din   <= '0;
        vif.cb_drv.rst_n <= '0;


        repeat(2) @(vif.cb_drv);


        vif.cb_drv.rst_n <= 1;

    endtask



    task run();

        reset();


        forever begin

            gen2drv.get(tr);


            vif.cb_drv.wr_en <= tr.wr_en;
            vif.cb_drv.rd_en <= tr.rd_en;
            vif.cb_drv.din   <= tr.din;


            @(vif.cb_drv);


            vif.cb_drv.wr_en <= 0;
            vif.cb_drv.rd_en <= 0;
            vif.cb_drv.din   <= '0;


            driven_count++;


            tr.print("DRIVER");

        end

    endtask


endclass



