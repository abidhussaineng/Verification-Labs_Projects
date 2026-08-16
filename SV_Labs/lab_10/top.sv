module top;

    parameter int DATA_WIDTH = 8;


    logic clk;

    always #5 clk = ~clk;

    initial begin
        clk = 0;
    end


    fifo_if #(DATA_WIDTH) intf(clk);


    sync_fifo dut (
        .clk       (clk),
        .rst_n     (intf.rst_n),
        .wr_en     (intf.wr_en),
        .rd_en     (intf.rd_en),
        .din       (intf.din),
        .dout      (intf.dout),
        .full      (intf.full),
        .empty     (intf.empty),
        .overflow  (intf.overflow),
        .underflow (intf.underflow)
    );


    test #(DATA_WIDTH) t;


    initial begin
        t = new(intf.DRV_MP, intf.MON_MP);
        t.run();
    end

endmodule
