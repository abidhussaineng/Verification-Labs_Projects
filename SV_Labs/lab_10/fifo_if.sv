`timescale 1ns/1ps

interface fifo_if #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH)
)(
    input logic clk
);


    logic rst_n;
    logic wr_en;
    logic rd_en;
    logic [DATA_WIDTH-1:0] din;


    logic [DATA_WIDTH-1:0] dout;
    logic full;
    logic empty;
    logic overflow;
    logic underflow;




    // Driver Clocking Block
    

    clocking cb_drv @(posedge clk);

        default input #1step output #1ns;


        output rst_n;
        output wr_en;
        output rd_en;
        output din;


        input dout;
        input full;
        input empty;
        input overflow;
        input underflow;


    endclocking


    // Monitor Clocking Block
 

clocking cb_mon @(posedge clk);

    default input #1ns;

    input rst_n;
    input wr_en;
    input rd_en;
    input din;

    input dout;
    input full;
    input empty;
    input overflow;
    input underflow;

endclocking

    modport DRV_MP ( clocking cb_drv );


    modport MON_MP ( clocking cb_mon );



    modport DUT (

        input clk,

        input rst_n,
        input wr_en,
        input rd_en,
        input din,

        output dout,
        output full,
        output empty,
        output overflow,
        output underflow

    );








endinterface
