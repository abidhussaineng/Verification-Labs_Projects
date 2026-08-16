`timescale 1ns/1ps

class driver #(parameter DATA_WIDTH = 32);



    virtual dut_if.driver_mp vif;


    mailbox #(slave_transaction #(DATA_WIDTH)) gen2drv;

    function new(
        virtual dut_if.driver_mp vif, 
        mailbox #(slave_transaction #(DATA_WIDTH)) gen2drv
    );
        this.vif     = vif;
        this.gen2drv = gen2drv;
    endfunction



    task drive (slave_transaction #(DATA_WIDTH) tr);
        

        // SETUP Phase: Set PSEL = 1, PENABLE = 0, drive addr & data

        @(vif.driver_cb);

        vif.driver_cb.psel    <= 1'b1;
        vif.driver_cb.penable <= 1'b0;
        vif.driver_cb.paddr   <= tr.paddr;
        vif.driver_cb.pwrite  <= tr.pwrite;
        
        if (tr.pwrite) begin
            vif.driver_cb.pwdata <= tr.pwdata;
        end



        // ACCESS Phase: Set PENABLE = 1 on the next clock cycle
    
        @(vif.driver_cb);

        vif.driver_cb.penable <= 1'b1;

        // Wait until the slave asserts pready == 1

        while (!vif.driver_cb.pready) begin

            @(vif.driver_cb);

        end

        if (!tr.pwrite) begin
            tr.prdata = vif.driver_cb.prdata;
        end

        // IDLE Phase: 
    
        @(vif.driver_cb);
        vif.driver_cb.psel    <= 1'b0;
        vif.driver_cb.penable <= 1'b0;

    endtask




    //  Main run loop
    task run();
        slave_transaction #(DATA_WIDTH) tr;

        // Drive initial IDLE state

        vif.driver_cb.psel    <= 1'b0;
        vif.driver_cb.penable <= 1'b0;

        forever begin
            gen2drv.get(tr);
            tr.display("DRIVER");
            drive(tr);
        end
    endtask

endclass