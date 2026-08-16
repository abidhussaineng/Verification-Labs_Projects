`timescale 1ns/1ps

module top;


    parameter int DATA_WIDTH = 8;
    parameter int DEPTH      = 16;


    logic clk;

    always #5 clk = ~clk;


    fifo_if #(.DATA_WIDTH(DATA_WIDTH),.DEPTH(DEPTH) ) intf (.clk(clk) );

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk       (clk),
        .rst_n     (intf.rst_n),
        .wr_en     (intf.wr_en),
        .rd_en     (intf.rd_en),
        .din       (intf.din),
        .dout      (intf.dout),
        .full      (intf.full),
        .empty     (intf.empty),
        .overflow  (intf.overflow),
        .underflow (intf.underflow),
        .count(intf.count)
    );

    // //  Assertion Checker Module Instantiation
     assertion_checker #( .DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH) ) u_assertion_checker (.vif (intf) );


    test #(.DATA_WIDTH(DATA_WIDTH),.DEPTH(DEPTH) ) ts;

    initial begin
        clk = 0;


        ts = new(intf.DRV_MP, intf.MON_MP);

        // this will Run the test and the test run will run the verification environment
        ts.run();
    end


    initial begin
        $monitor("[%0t] : initial signals : rst_n=%b wr_ptr=%b rd_ptr=%b full=%b empty=%b",
                 $time, intf.rst_n, dut.wr_ptr, dut.rd_ptr, intf.full, intf.empty);
    end

endmodule