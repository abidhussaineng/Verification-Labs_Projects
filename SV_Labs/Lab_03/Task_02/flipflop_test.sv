///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : flipflop_test.sv
// Title       : Flipflop Testbench Module
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the Flipflop testbench module
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////

module testflop ();
timeunit 1ns;

logic reset;
logic [7:0] qin,qout;

// ---- clock generator code begin------
`define PERIOD 10
logic clk = 1'b1;

always

    #(`PERIOD/2)clk = ~clk;

// ---- clock generator code end------


flipflop DUV(.*);

default clocking cb @ ( posedge clk);

default input #1step output #4ns;

output reset;
output qin;
input qout;

endclocking 


initial begin

cb.reset <= 1'b1;
cb.qin <= 8'h00;

##3;
cb.reset <= 1'b0;

for ( int i = 0 ; i <10 ; i++)
begin
cb.qin <= i+8'h00;

##1;

end
##5;
$display("[%0t ns] TEST PASSED - Simulation Complete", $time);
$finish;

end

endmodule













