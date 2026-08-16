`timescale 1ns/1ps

interface fifo_if #(
parameter DATA_WIDTH = 8,
parameter DEPTH = 16,
parameter ADDR_WIDTH = $clog2(DEPTH)
)
();


logic clk;
logic rst_n;



// FIFO Inputs

logic wr_en;
logic rd_en;

logic [DATA_WIDTH-1:0] din;



// FIFO Outputs

logic [DATA_WIDTH-1:0] dout;

logic full;
logic empty;

logic overflow;
logic underflow;

logic [ADDR_WIDTH:0] count;




modport dut (

    input  clk,
    input  rst_n,

    input  wr_en,
    input  rd_en,

    input  din,

    output dout,

    output full,
    output empty,

    output overflow,
    output underflow,

    output count

);



//------------------------------------------------
// Testbench Modport
//------------------------------------------------
modport TB (

    input  clk,
    input  rst_n,

    output wr_en,
    output rd_en,

    output din,

    input dout,

    input full,
    input empty,

    input overflow,
    input underflow,

    input count

);


endinterface
