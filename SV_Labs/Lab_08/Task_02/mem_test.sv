///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : mem_test.sv
// Title       : Memory Testbench Module
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the Memory testbench module
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////

// class based randomization

class MemTrans;

    rand bit [7:0] data;
    randc bit [4:0] addr;

    constraint c_ascii {
        data inside {[8'h20:8'h7F]};
    }

    constraint c_letters {
        data inside {[8'h41:8'h5A], [8'h61:8'h7A]};
    }

    constraint c_weighted_letters {
        data dist {
            [8'h41:8'h5A] :/ 80,
            [8'h61:8'h7A] :/ 20
        };
    }

    function new ( bit [7:0] d = 8'h00, bit [4:0] a = 5'h00 );
        this.data = d;
        this.addr = a;
    endfunction

endclass

////////////////////////////////////////////////////////////////////////////
module mem_test ( 
    mem_if.master tb_bus
);

    // SYSTEMVERILOG: timeunit and timeprecision specification
    timeunit 1ns;
    timeprecision 1ns;

    // SYSTEMVERILOG: new data types - bit, logic
    bit         debug = 1;
    logic [7:0] rdata;      // stores data read from memory for checking

    // -------------------------------------------------------------------
    // 2. Covergroup Declaration
    // -------------------------------------------------------------------
    covergroup mem_cov @(posedge tb_bus.clk);
        option.per_instance = 1;

        // a. Coverpoint for address using automatic bins
        cov_addr: coverpoint tb_bus.addr;

        // b. Coverpoint for data_in with explicit scalar bins
        cov_data_in: coverpoint tb_bus.data_in {
            bins uppercase = {[8'h41:8'h5A]};
            bins lowercase = {[8'h61:8'h7A]};
            bins others    = default;
        }

        // b. Coverpoint for data_out with explicit scalar bins
        cov_data_out: coverpoint tb_bus.data_out {
            bins uppercase = {[8'h41:8'h5A]};
            bins lowercase = {[8'h61:8'h7A]};
            bins others    = default;
        }
    endgroup

    // 3. Instantiate the covergroup
    mem_cov m_cov = new();

    // Monitor Results / Timeout Block
    initial begin
        $timeformat(-9, 0, " ns", 9);
        #40000ns $display("MEMORY TEST TIMEOUT");
        $finish;
    end

    // -------------------------------------------------------------------
    // Void Function: printstatus
    // -------------------------------------------------------------------
    function void printstatus(input int status);
        if (status == 0) begin
            $display("----------------------------------------");
            $display("   TEST PASSED - Total Errors: %0d", status);
            $display("----------------------------------------");
        end else begin
            $display("----------------------------------------");
            $display("   TEST FAILED - Total Errors: %0d", status);
            $display("----------------------------------------");
        end
    endfunction

    // -------------------------------------------------------------------
    // Initial Block
    // -------------------------------------------------------------------
    initial begin : memtest
        int error_status;

        // Initialize signals through the interface
        tb_bus.read    = 0;
        tb_bus.write   = 0;
        tb_bus.addr    = 0;
        tb_bus.data_in = 0;

        #20;

        // 1. Clear Memory Test
        $display("Clear Memory Test");
        error_status = 0;

        for (int i = 0; i < 32; i++) begin 
            tb_bus.write_mem(.w_addr(i[4:0]), .w_data(8'h00), .debug(debug));
        end

        for (int i = 0; i < 32; i++) begin 
            tb_bus.read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));

            if (rdata !== 8'h00) begin
                error_status++;
                $display("[%0t] ERROR: Clear Test Mismatch at Addr 0x%0h | Expected: 0x00, Got: 0x%0h", 
                         $time, i, rdata);
            end
        end
        printstatus(.status(error_status));

        // 2. Data = Address Test
        $display("Data = Address Test");
        error_status = 0; 

        for (int i = 0; i < 32; i++) begin
            tb_bus.write_mem(.w_addr(i[4:0]), .w_data(i[7:0]), .debug(debug));
        end

        for (int i = 0; i < 32; i++) begin
            tb_bus.read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));

            if (rdata !== i[7:0]) begin
                error_status++;
                $display("[%0t] ERROR: Data=Address Mismatch at Addr 0x%0h | Expected: 0x%0h, Got: 0x%0h", 
                         $time, i, i[7:0], rdata);
            end
        end

        printstatus(.status(error_status));

        // 3. Read-After-Write Test
        error_status = 0;
        tb_bus.write_read_mem(.ustp_reg_no(31), .err_count(error_status), .debug(debug));  

        printstatus(.status(error_status));

        // Class-based Randomization Initializations
        $display("Random Data Test");
        error_status = 0;

        begin
            MemTrans trans;
            trans = new();

            trans.c_ascii.constraint_mode(0);
            trans.c_letters.constraint_mode(0);
            trans.c_weighted_letters.constraint_mode(1);

            for (int i = 0; i < 32; i++) begin
                if (!trans.randomize()) begin
                    $display("[%0t] ERROR: Randomization failed at iteration %0d", $time, i);
                end

                $display("[%0t] Addr: 0x%0h | Data: 0x%0h ('%c')", $time, trans.addr, trans.data, trans.data);

                tb_bus.write_mem(.w_addr(trans.addr), .w_data(trans.data), .debug(debug));
                tb_bus.read_mem(.r_addr(trans.addr), .r_data(rdata), .debug(debug));

                if (rdata !== trans.data) begin
                    error_status++;
                    $display("[%0t] ERROR: Random Test Mismatch at Addr 0x%0h | Expected: 0x%0h, Got: 0x%0h", 
                             $time, trans.addr, trans.data, rdata);
                end
            end
        end

        printstatus(.status(error_status));
        $finish;
    end

endmodule
