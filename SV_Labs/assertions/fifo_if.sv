`timescale 1ns/1ps

interface fifo_if #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH)
) 
(
    input logic clk
);

    bit rst_n;
    bit wr_en;
    bit rd_en;
    bit [DATA_WIDTH-1:0] din;

    bit [DATA_WIDTH-1:0] dout;
    bit full;
    bit empty;
    bit overflow;
    bit underflow;
    bit [ADDR_WIDTH:0] count;


    
    // Driver Clocking Block 
    
    clocking cb_drv @(posedge clk);
        default input #1step output #1ns;
        output wr_en, rd_en, din, rst_n;
        input  dout, full, empty, overflow, underflow, count;
    endclocking 


    // Monitor Clocking Block (For Sampling DUT Outputs)
    
    clocking cb_mon @(posedge clk);
        default input #1step output #1ns;
        input wr_en, rd_en, din, rst_n;
        input dout, full, empty, overflow, underflow, count;
    endclocking  


    
    // Modports

    // DUT Modport 
    modport DUT (
        input  clk, rst_n, wr_en, rd_en, din,
        output dout, full, empty, overflow, underflow, count
    );

    // Driver Modport 
    modport DRV_MP (
        clocking cb_drv,
        output   rst_n
    );

    // Monitor Modport (Tied to Monitor Clocking Block)
    modport MON_MP (
        clocking cb_mon
    );

endinterface
