`timescale 1ns/1ps


module tb_sync_fifo;


    parameter DATA_WIDTH = 8;
    parameter DEPTH      = 16;


    //--------------------------------------
    // Interface Instance
    //--------------------------------------

    fifo_if #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) 
    
    
    fifo_bus();



    //--------------------------------------
    // DUT Connection
    //--------------------------------------

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) DUT (

        .clk        (fifo_bus.clk),
        .rst_n      (fifo_bus.rst_n),

        .wr_en      (fifo_bus.wr_en),
        .rd_en      (fifo_bus.rd_en),

        .din        (fifo_bus.din),

        .dout       (fifo_bus.dout),

        .full       (fifo_bus.full),
        .empty      (fifo_bus.empty),

        .overflow   (fifo_bus.overflow),
        .underflow  (fifo_bus.underflow),

        .count      (fifo_bus.count)

    );



    //--------------------------------------
    // Clock Generation
    //--------------------------------------

    initial begin

        fifo_bus.clk = 0;

        forever #5 fifo_bus.clk = ~fifo_bus.clk;

    end



    //--------------------------------------
    // Reset Task
    //--------------------------------------

    task reset_fifo();

        begin

            fifo_bus.rst_n = 0;

            fifo_bus.wr_en = 0;
            fifo_bus.rd_en = 0;

            fifo_bus.din   = 0;


            #20;


            fifo_bus.rst_n = 1;


            #10;

        end

    endtask



    //--------------------------------------
    // Write Task
    //--------------------------------------

    task write_fifo(input logic [DATA_WIDTH-1:0] data);


        begin


            @(posedge fifo_bus.clk);


            fifo_bus.wr_en <= 1;

            fifo_bus.din   <= data;



            @(posedge fifo_bus.clk);


            fifo_bus.wr_en <= 0;


        end


    endtask



    //--------------------------------------
    // Read Task
    //--------------------------------------

    task read_fifo();


        begin


            @(posedge fifo_bus.clk);


            fifo_bus.rd_en <= 1;



            @(posedge fifo_bus.clk);


            fifo_bus.rd_en <= 0;


        end


    endtask

    //--------------------------------------
    // Test Sequence
    //--------------------------------------
    initial begin

        reset_fifo();



        //----------------------------------
        // Write Test
        //----------------------------------

        write_fifo(8'h11);

        write_fifo(8'h22);

        write_fifo(8'h33);



        //----------------------------------
        // Read Test
        //----------------------------------

        read_fifo();

        read_fifo();

        read_fifo();



        #50;


        $finish;


    end



    //--------------------------------------
    // Monitor
    //--------------------------------------

    always @(posedge fifo_bus.clk) begin


        $display(
        "TIME=%0t | WR=%b RD=%b DIN=%h DOUT=%h FULL=%b EMPTY=%b COUNT=%0d",
        $time,
        fifo_bus.wr_en,
        fifo_bus.rd_en,
        fifo_bus.din,
        fifo_bus.dout,
        fifo_bus.full,
        fifo_bus.empty,
        fifo_bus.count
        );


    end


endmodule