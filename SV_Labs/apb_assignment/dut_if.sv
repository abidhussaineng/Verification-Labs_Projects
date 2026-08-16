`timescale 1ns/1ps


interface dut_if;

  bit pclk;
  bit rst_n;
  logic [31:0] paddr;
  bit psel;
  bit penable;
  bit pwrite;
  bit [31:0] pwdata;
  bit pready;
  bit [31:0] prdata;
  
  // Driver Clocking block
  clocking driver_cb @(posedge pclk);
    output paddr, psel, penable, pwrite, pwdata;
    input  prdata, pready;
  endclocking

  // Slave Clocking block
  clocking slave_cb @(posedge pclk);
    input  paddr, psel, penable, pwrite, pwdata;
    output prdata, pready;
  endclocking

  // Monitor Clocking block 
  clocking monitor_cb @(posedge pclk);
    input paddr, psel, penable, pwrite, prdata, pwdata, pready, rst_n;
  endclocking

  // Modports
  modport driver_mp  (clocking driver_cb);
  modport slave_mp   (clocking slave_cb);
  modport monitor_mp (clocking monitor_cb);

endinterface