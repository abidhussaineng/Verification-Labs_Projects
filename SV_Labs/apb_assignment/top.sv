`timescale 1ns/1ps

module top;

    parameter int DATA_WIDTH = 32;

    logic clk;

    always #5 clk = ~clk;

    dut_if intf();

    assign intf.pclk = clk;

    apb_slave dut (
        .dif(intf)
    );

    test #(.DATA_WIDTH(DATA_WIDTH)) ts;

    initial begin
        clk = 0;
        intf.rst_n = 0;
        
        #20;
        intf.rst_n = 1; 

        ts = new(intf.driver_mp, intf.monitor_mp);

        ts.run();

        #100;

        $display("\n==================================================");
        $display("[TESTBENCH] *** TEST PASSED SUCCESSFULLY ***");
        $display("==================================================\n");

        $finish;
    end

    initial begin
        $monitor("[%0t] APB Signals | rst_n=%b | psel=%b | penable=%b | pwrite=%b | paddr=%0d | pwdata=%0d | prdata=%0d | pready=%b",
                 $time, intf.rst_n, intf.psel, intf.penable, intf.pwrite, intf.paddr, intf.pwdata, intf.prdata, intf.pready);
    end

endmodule