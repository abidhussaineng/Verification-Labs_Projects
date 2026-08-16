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

module mem_test ( 
    input  logic       clk, 
    output logic       read, 
    output logic       write, 
    output logic [4:0] addr, 
    output logic [7:0] data_in,  // data TO memory
    input  wire  [7:0] data_out  // data FROM memory
);

    // SYSTEMVERILOG: timeunit and timeprecision specification
    timeunit 1ns;
    timeprecision 1ns;

    // SYSTEMVERILOG: new data types - bit, logic
    bit         debug = 1;
    logic [7:0] rdata;      // stores data read from memory for checking
    logic [7:0] rand_val;

    // Monitor Results / Timeout Block
    initial begin
        $timeformat(-9, 0, " ns", 9);
        #40000ns $display("MEMORY TEST TIMEOUT");
        $finish;
    end

    // -------------------------------------------------------------------
    // Task: write_mem
    // -------------------------------------------------------------------
    task write_mem (
        input logic [4:0] w_addr,
        input logic [7:0] w_data,
        input logic       debug = 0
    );
        @(negedge clk);
        write   = 1'b1;
        read    = 1'b0;
        addr    = w_addr;
        data_in = w_data;

	if (debug) begin
    $display("[%0t] WRITE: addr = 0x%0h | data = 0x%0h ('%c')", $time, w_addr, w_data,w_data);
	end
        @(negedge clk);
        write = 1'b0;
    endtask

    // -------------------------------------------------------------------
    // Task: read_mem
    // -------------------------------------------------------------------
    task read_mem (
        input  logic [4:0] r_addr,
        output logic [7:0] r_data,
        input  logic       debug = 0
    );
        @(negedge clk);
        write = 1'b0;
        read  = 1'b1;
        addr  = r_addr;

        @(posedge clk);
        #1;
        r_data = data_out; 

        if (debug) begin
		
	$display("[%0t] READ : addr = 0x%0h | data = 0x%0h ('%c')", $time, r_addr, r_data, r_data);
        
	end

        @(negedge clk);
        read = 1'b0;
    endtask

    // -------------------------------------------------------------------
    // Task: write_read_mem
    // -------------------------------------------------------------------
    task write_read_mem (
        input int ustp_reg_no,
        inout int err_count
    );
        logic [7:0] expected_data;
        logic [7:0] actual_data;

        $display("\n=== Executing write_read_mem Test (Reg No: %0d) ===", ustp_reg_no);

        // Write Phase
        for (int i = 0; i < 32; i++) begin
            expected_data = i * ustp_reg_no;
            write_mem(.w_addr(i[4:0]), .w_data(expected_data), .debug(debug));
        end

        // Read Phase 
        for (int i = 0; i < 32; i++) begin
            expected_data = i * ustp_reg_no;
            read_mem(.r_addr(i[4:0]), .r_data(actual_data), .debug(debug));

            if (actual_data !== expected_data) begin
                err_count++;
                $display("[%0t] ERROR: Read-After-Write Mismatch at Addr 0x%0h | Expected: 0x%0h, Got: 0x%0h", 
                         $time, i, expected_data, actual_data);
            end
        end
    endtask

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
	
        // Initialize signals
        read    = 0;
        write   = 0;
        addr    = 0;
        data_in = 0;

        #20;

        // 1. Clear Memory Test

        $display("Clear Memory Test");

        error_status = 0;


        for (int i = 0; i < 32; i++) begin 
            write_mem(.w_addr(i[4:0]), .w_data(8'h00), .debug(debug));
        end

        for (int i = 0; i < 32; i++) begin 
            read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));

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
            write_mem(.w_addr(i[4:0]), .w_data(i[7:0]), .debug(debug));
        end

        for (int i = 0; i < 32; i++) begin
            read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));

            if (rdata !== i[7:0]) begin
                error_status++;
                $display("[%0t] ERROR: Data=Address Mismatch at Addr 0x%0h | Expected: 0x%0h, Got: 0x%0h", 
                         $time, i, i[7:0], rdata);
            end
        end

        printstatus(.status(error_status));



        // 3. Read-After-Write Test
        error_status = 0;
        write_read_mem(.ustp_reg_no(31), .err_count(error_status));  

        printstatus(.status(error_status));


 //====================== randamize test ==========================//
 // ==============================================================//

$display("\n===  Unconstrained Random Data Test ===");
        error_status = 0;

        for (int i = 0; i < 32; i++) begin
            rand_val = $urandom();
            write_mem(.w_addr(i[4:0]), .w_data(rand_val), .debug(debug));
        end

        for (int i = 0; i < 32; i++) begin
            read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));
        end
  printstatus(.status(error_status));


 // ==============================================================//

$display("\n=== Printable ASCII Character Test (0x20 - 0x7F) ===");
        error_status = 0;

        for (int i = 0; i < 32; i++) begin
            rand_val = $urandom_range(8'h20, 8'h7F);
            write_mem(.w_addr(i[4:0]), .w_data(rand_val), .debug(debug));
        end

        for (int i = 0; i < 32; i++) begin
            read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));
        end
  printstatus(.status(error_status));


 // ==============================================================//


        //  Weighted Letter Test (80% Uppercase, 20% Lowercase)
      
        $display("\n=== Weighted Letter Test (80%% Uppercase) ===");


        error_status = 0;

        // Write phase using std::randomize with inline dist constraint

        for (int i = 0; i < 32; i++) begin
            if (!std::randomize(rand_val) 
		
		with {rand_val dist { [8'h41 : 8'h5A] := 80, [8'h61 : 8'h7A] := 20 };}) 

	   begin
                $error("Randomization failed!");
            end

            write_mem(.w_addr(i[4:0]), .w_data(rand_val), .debug(debug));
        end

        // Read phase
        for (int i = 0; i < 32; i++) begin
            read_mem(.r_addr(i[4:0]), .r_data(rdata), .debug(debug));
        end

        printstatus(.status(error_status));



 $finish;
    end

endmodule












