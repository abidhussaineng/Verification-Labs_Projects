timeunit 1ns;
timeprecision 1ns;

interface mem_if (input logic clk);
    logic       read;
    logic       write;
    logic [4:0] addr;
    logic [7:0] data_in;
    logic [7:0] data_out;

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
            $display("[%0t] WRITE: addr = 0x%0h, data = 0x%0h", $time, w_addr, w_data);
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
            $display("[%0t] READ : addr = 0x%0h, data = 0x%0h", $time, r_addr, r_data);
        end

        @(negedge clk);
        read = 1'b0;
    endtask

    // -------------------------------------------------------------------
    // Task: write_read_mem
    // -------------------------------------------------------------------
    task write_read_mem (
        input int ustp_reg_no,
        inout int err_count,
        input logic debug = 0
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

    // Modport for the Testbench (Master) with Task Imports
    modport master (
        input  clk,
        output read,
        output write,
        output addr,
        output data_in,
        input  data_out,
        import write_mem,
        import read_mem,
        import write_read_mem
    );

    // Modport for the Memory Design (Slave)
    modport slave (
        input  clk,
        input  read,
        input  write,
        input  addr,
        input  data_in,
        output data_out
    );

endinterface : mem_if
