///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : counter.sv
// Title       : Simple class
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Counter class hierarchy with limit validation & rollover
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////

// Base class
class Counter;

  protected int count;
  protected int max;
  protected int min;

  // Method to assign greater argument to max and lesser to min

  function void check_limit(int val1, int val2);
    if (val1 >= val2) begin
      max = val1;
      min = val2;
    end else begin
      max = val2;
      min = val1;
    end
  endfunction

  // Method to validate and set count within limits

  function void check_set(int set);
    if (set < min || set > max) 

begin
      $display("[WARNING] Value (%0d) outside limits [%0d : %0d]. Setting count to min (%0d).", 
               set, min, max, min);
      count = min;
    end else 
begin
      count = set;
    end

  endfunction

  // Class Constructor with default values
  function new (int val = 0, int limit1 = 100, int limit2 = 0);
    check_limit(limit1, limit2);
    check_set(val);
  endfunction

  // Method to load value safely within limits
  function void load (int val);
    check_set(val);
  endfunction

  // Method to return count
  function int getcount ();
    return count;
  endfunction

endclass


// Subclass 1: upcounter 
class upcounter extends Counter;

  function new (int val = 0, int limit1 = 100, int limit2 = 0);
    super.new(val, limit1, limit2);
  endfunction

  function void next();
    if (count >= max) begin
      count = min; // Rollover to min
    end else begin
      count++;
    end
    $display("[UPCOUNTER]   Count = %0d (Limits: %0d to %0d)", count, min, max);
  endfunction

endclass


// Subclass 2: downcounter 
class downcounter extends Counter;

  function new (int val = 0, int limit1 = 100, int limit2 = 0);
    super.new(val, limit1, limit2);
  endfunction

  function void next();
    if (count <= min) begin
      count = max; 
    end else begin
      count--;
    end
    $display("[DOWNCOUNTER] Count = %0d (Limits: %0d to %0d)", count, min, max);
  endfunction

endclass


// Testbench Module
module counterclass;

  initial begin
    upcounter   uc;
    downcounter dc;

    $display("=== 1. Testing Limit & Warning Validation ===");

    uc = new(15, 0, 10);
    $display("uc initial count: %0d\n", uc.getcount());


    $display("=== 2. Testing Upcounter Rollover (Range 1 to 3) ===");


    uc = new(2, 3, 1); // min=1, max=3, initial=2
    $display("uc initial: %0d", uc.getcount());
    uc.next(); // 2 to 3
    uc.next(); // 3 to 1 
    uc.next(); // 1 to 2


    $display("\n=== 3. Testing Downcounter Rollover (Range 10 to 12) ===");
    dc = new(11, 10, 12); // min=10, max=12, initial=11
    $display("dc initial: %0d", dc.getcount());
    dc.next(); // 11 to 10
    dc.next(); // 10 to 12 (rollover)
    dc.next(); // 12 to 11


    $display("\n=== 4. Testing Load Limit Validation ===");
    dc.load(99); // Exceeds max (12), triggers warning and sets count to min (10)
    $display("dc count after invalid load: %0d", dc.getcount());
  end

endmodule
