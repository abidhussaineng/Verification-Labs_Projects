
// ---------------------------------------------------------
// 1. Class Structure & Instantiation
// ---------------------------------------------------------
class Student;
  string name;
  int age;
  
  function void display();
    $display(name, age);
  endfunction
endclass

// Instantiating Objects
// (Typically inside a module or program block)
Student s1;
Student s2;
s1 = new();
s2 = new();
s1.name = "Ali";
s1.age = 20;
s2.name = "Sara";
s2.age = 22;

// ---------------------------------------------------------
// 2. Class Declarations in Modules and Packages
// ---------------------------------------------------------
module sysmod;
  class Transaction;
    int txn_id;
  endclass
endmodule

package net_pkg;
  class Packet;
    logic [3:0] hdr;
    logic [7:0] data_field;
    bit chk_bit;
  endclass
endpackage

// ---------------------------------------------------------
// 3. Constructor and Display Function Example
// ---------------------------------------------------------
class myPacket;
  bit [2:0] header;
  bit encode;
  bit [2:0] mode;
  bit [7:0] data;
  bit stop;
  
  function new (bit [2:0] header = 3'h1, bit [2:0] mode = 5);
    this.header = header;
    this.encode = 0;
    this.mode = mode;
    this.stop = 1;
  endfunction
  // ... display function omitted for brevity
endclass

// ---------------------------------------------------------
// 4. Class Handles and Null Pointer Error Example
// ---------------------------------------------------------
class Packet;
  int count;
endclass

module tb;
  Packet pkt; // Note: This "handle" now points to NULL
  
  initial begin
    if (pkt == null)
      $display ("Packet handle 'pkt' is null");
    
    // Expect a run-time error here because object is not created
    $display ("count = %0d", pkt.count); 
  end
endmodule

// Correct Initialization
// pkt = new(); // Create the object and store its handle in pkt

// ---------------------------------------------------------
// 5. Handle Copying vs Object Copying
// ---------------------------------------------------------
// pkt = new(); 
// pkt.count = 16'habcd;
// pkt2 = pkt; // Copy the handle, not the object. Both point to same object.

// ---------------------------------------------------------
// 6. Accessing Object Members Using Dot (.) Operator
// ---------------------------------------------------------
// DataBlock obj1 = new;
// obj1.value = 10;

// DataBlock obj2 = new;
// obj2.assign_val(25);

// ---------------------------------------------------------
// 7. Explicit Constructors and the 'this' Keyword
// ---------------------------------------------------------
class Packet_this_ex;
  bit [31:0] addr;
  function new (bit [31:0] addr);
    this.addr = addr; 
  endfunction
endclass

// ---------------------------------------------------------
// 8. Static Variables and Static Functions
// ---------------------------------------------------------
class Packet_static_ex;
  static int static_ctr = 0;
  int ctr = 0;
  
  function new (bit [15:0] ad, bit [7:0] d);
    static_ctr++;
    ctr++;
  endfunction

  static function get_pkt_ctr ();
    // Note: Static functions cannot access non-static class members
    // $display ("ctr=%0d", ctr); // This would cause an error
    $display ("static_ctr=%0d", static_ctr);
  endfunction
endclass
// Called via: Packet_static_ex::get_pkt_ctr();

// ---------------------------------------------------------
// 9. Inheritance and the 'super' Keyword
// ---------------------------------------------------------
class extPacket extends Packet_this_ex;
  function new(bit [31:0] addr);
    super.new(addr); // Explicitly call base class constructor
  endfunction

  function display();
    super.display(); // Call base class display method
    $display ("[Child] addr = 0x%0h", addr);
  endfunction
endclass

// ---------------------------------------------------------
// 10. Class Aggregation (Has-A Relationship)
// ---------------------------------------------------------
class PacketGroup;
  Packet_this_ex p1;
  Packet_this_ex p2;
  
  function new(input int base, v1, v2);
    p1 = new(base, v1);
    p2 = new(base+1, v2);
  endfunction
endclass

// ---------------------------------------------------------
// 11. Inheritance (Extending a Parent Class)
// ---------------------------------------------------------
class ExtPacket2 extends Packet_this_ex;
  int data; 
  function new (int addr, data);
    super.new (addr); 
    this.data = data;
  endfunction
endclass

// ---------------------------------------------------------
// 12. Object Assignment & Dynamic Casting ($cast)
// ---------------------------------------------------------
// Assuming 'bc' is a base-class handle and 'sc', 'sc2' are sub-class handles
// bc = sc;             // Assign sub-class to base-class handle (Valid)
// sc = bc;             // Illegal assignment directly
// $cast (sc2, bc);     // Dynamic cast (Valid workaround)

// ---------------------------------------------------------
// 13. Polymorphism & Virtual Methods
// ---------------------------------------------------------
// Inside Base Class:
// virtual function void display (); 
//   $display ("[Base] addr = 0x%0h", addr);
// endfunction

// ---------------------------------------------------------
// 14. Abstract Classes (Virtual Classes)
// ---------------------------------------------------------
virtual class Shape;
  pure virtual function void draw();
endclass

// ---------------------------------------------------------
// 15. Extern Methods
// ---------------------------------------------------------
class ABC;
  extern function void display(); 
endclass

function void ABC::display(); 
  $display ("Hello world");
endfunction


// ============================================================================
// PART 2: INTERFACES & VIRTUAL INTERFACES
// ============================================================================

// ---------------------------------------------------------
// 1. Basic Interface Definition & Instantiation
// ---------------------------------------------------------
interface bus_if(input logic clk);
  logic reset_n;
  logic valid;
  logic ready;
  logic [7:0] data;
endinterface

// Instantiation:
// bus_if bus0(clk);

// ---------------------------------------------------------
// 2. Virtual Interface (Dynamic Object Reference)
// ---------------------------------------------------------
// virtual bus_if vif; // handle only
// initial begin
//   vif = bus0; // refer to bus0 static hierarchy
//   vif.data = 8'hA5; 
// end

// ---------------------------------------------------------
// 3. Driver Class Storing a Virtual Handle
// ---------------------------------------------------------
class basic_driver;
  virtual bus_if vif;
  function new(virtual bus_if vif);
    this.vif = vif;
  endfunction
endclass

// ---------------------------------------------------------
// 4. Connecting Interface to DUT & Injecting Reference
// ---------------------------------------------------------
// bus_if bus0(clk);
// dut u_dut (.clk(bus0.clk), .reset_n(bus0.reset_n) /*...*/);
// basic_driver drv;
// initial begin
//   drv = new(bus0); // inject reference
//   drv.send(8'hA5);
// end


// ============================================================================
// PART 3: ARCHITECTURAL CONCEPTS (DEEP COPY & MAILBOXES)
// ============================================================================

// ---------------------------------------------------------
// 1. Transaction Class with Deep Copying
// ---------------------------------------------------------
class DeepTransaction;
  rand bit [7:0] data_in;
  bit [7:0]       data_out;

  // Custom deep copy method
  function DeepTransaction copy();
    DeepTransaction tr = new();
    tr.data_in  = this.data_in;
    tr.data_out = this.data_out;
    return tr;
  endfunction
endclass

// ---------------------------------------------------------
// 2. Generator Using Typed Mailboxes
// ---------------------------------------------------------
class DeepGenerator;
  // Typed mailboxes
  mailbox #(DeepTransaction) mbx_driver;
  mailbox #(DeepTransaction) mbx_scoreboard;

  function new(mailbox #(DeepTransaction) mbx_drv, mailbox #(DeepTransaction) mbx_scb);
    this.mbx_driver = mbx_drv;
    this.mbx_scoreboard = mbx_scb;
  endfunction

  task run();
    DeepTransaction tr;
    forever begin
      tr = new();
      if (!tr.randomize()) $display("Randomization failed");
      
      // Deep object copying prevents the driver from consuming 
      // the message before the scoreboard can access it
      mbx_driver.put(tr.copy());
      mbx_scoreboard.put(tr.copy());
    end
  endtask
endclass

// ---------------------------------------------------------
// 3. Threading and Synchronization Overview
// ---------------------------------------------------------
module threading_example;
  initial begin
    // 1. fork join: Waits for all child threads to finish
    $display("Starting fork...join");
    fork
      #10 $display("Thread A finished");
      #20 $display("Thread B finished");
    join
    $display("Parent block resumes (Time: %0t)", $time);

    // 2. fork join_any: Waits for the first child thread to finish
    $display("\nStarting fork...join_any");
    fork
      #10 $display("Thread C finished");
      #20 $display("Thread D finished");
    join_any
    $display("Parent block resumes immediately after Thread C (Time: %0t)", $time);

    // 3. fork join_none: Does not wait for any child threads
    $display("\nStarting fork...join_none");
    fork
      #10 $display("Thread E finished");
      #20 $display("Thread F finished");
    join_none
    $display("Parent block resumes immediately (Time: %0t)", $time);
  end
endmodule


// ============================================================================
// PART 4: SYSTEMVERILOG CHEAT SHEET (LAYERED TESTBENCH)
// ============================================================================

// ==========================================
// 1. TRANSACTION EXAMPLES
// ==========================================

// Basic Transaction Definition
class Transaction;
  rand bit [3:0] a;
  rand bit [3:0] b;
  bit [4:0] c;
  
  function void display(string prefix="");
    $display("%s - a = %0d, b = %0d", prefix, a, b);
  endfunction
endclass

// Transaction inside a Package
package abc;
  class PkgTransaction;
    rand bit [3:0] a;
    rand bit [3:0] b;
    bit [4:0] c;
    
    function void display();
      $display("- a = %0d, b = %0d",a,b);
    endfunction
  endclass
endpackage

program automatic test_pkg;
  import abc::*;
  PkgTransaction tr;
  // Code here
endprogram

// Instantiation Using new() - Default Constructor
program automatic test_def_const;
  class DefTransaction;
    rand bit [3:0] a;
    rand bit [3:0] b;
    bit [3:0] c;
    
    function display();
      $display("----------------------------");
      $display("a = %d, b=%d, c=%d", a, b, c);
      $display("----------------------------");
    endfunction
  endclass

  initial begin
    DefTransaction tr;
    tr = new();
    tr.display();
  end
endprogram

// Instantiation Using new() - Customized Constructor
program automatic test_cust_const;
  class CustTransaction;
    rand bit [3:0] a;
    rand bit [3:0] b;
    bit [3:0] c;
    
    function new(bit [3:0] a, bit [3:0] b, bit [4:0] c);
      this.a = a;
      this.b = b;
      this.c = c;
    endfunction
    
    function display();
      $display("----------------------------------------------------");
      $display("a = %d, b=%d, c=%d", a, b, c);
      $display("----------------------------------------------------");
    endfunction
  endclass

  initial begin
    CustTransaction tr;
    tr = new(1, 2, 3);
    tr.display();
  end
endprogram

// ==========================================
// 2. TRANSACTOR COMPONENTS
// ==========================================

// Generic Transactor
class Transactor; // Generic class
  Transaction tr;
  task run();
    forever begin
      // Get transaction from upstream block
      // Do some processing
      // Send it to downstream block
    end
  endtask
endclass

// Basic Generator
class generator;
  int repeat_count;
  mailbox gen2driv;
  
  function new(mailbox gen2driv, int repeat_count);
    this.repeat_count = repeat_count;
    this.gen2driv = gen2driv;
  endfunction
  
  task run();
    Transaction trans;
    int i=1;
    repeat(repeat_count) begin
      trans = new(); // Assuming custom constructor if args passed: new(1*i,2*i, 0);
      trans.a = 1*i; trans.b = 2*i; trans.c = 0;
      trans.display("[Generator]");
      gen2driv.put(trans);
      i++;
    end
  endtask
endclass

// Driver
class driver;
  mailbox gen2driv;
  int repeat_count;
  virtual ra_intf rinf; // Assume ra_intf exists
  
  function new(mailbox gen2driv, int repeat_count, virtual ra_intf rinf);
    this.gen2driv = gen2driv;
    this.repeat_count = repeat_count;
    this.rinf = rinf;
  endfunction
  
  task run();
    Transaction trans;
    repeat(repeat_count) begin
      gen2driv.get(trans);
      trans.display("[DRIVER]");
      drive_signals(trans.a, trans.b);
    end
  endtask
  
  task drive_signals(input logic [3:0] a, b);
    @(posedge rinf.clk); rinf.a <= a; rinf.b <= b; rinf.valid <= 1;
    @(posedge rinf.clk); rinf.valid <= 0;
    @(posedge rinf.clk);
  endtask
endclass

// Monitor
class monitor;
  mailbox mon2scb;
  int repeat_count;
  virtual ra_intf rinf;
  
  function new(mailbox mon2scb, int repeat_count, virtual ra_intf rinf);
    this.mon2scb = mon2scb;
    this.repeat_count = repeat_count;
    this.rinf = rinf;
  endfunction
  
  task run();
    Transaction trans;
    int ncount = 0;
    while(ncount<repeat_count) begin
      @(posedge rinf.clk);
      if(!rinf.reset && rinf.valid) begin
        @(posedge rinf.clk);
        trans = new(); // Assume args populated: new(rinf.a, rinf.b, rinf.c);
        trans.a = rinf.a; trans.b = rinf.b; trans.c = rinf.c;
        mon2scb.put(trans);
        trans.display("[Monitor]");
        ncount++;
      end
    end
  endtask
endclass

// Basic Scoreboard
class scoreboard;
  mailbox mon2scb;
  mailbox gen2drv;
  int repeat_count;
  
  function new(mailbox gen2drv, mailbox mon2scb, int repeat_count);
    this.mon2scb = mon2scb;
    this.gen2drv = gen2drv;
    this.repeat_count = repeat_count;
  endfunction
  
  task run();
    Transaction t_fromdrv, t_frommon;
    int ncount = 0, nsuccess =0, nfails = 0;
    while(ncount<repeat_count) begin
      gen2drv.get(t_fromdrv);
      mon2scb.get(t_frommon);
      if ((t_fromdrv.a+t_fromdrv.b)!=t_frommon.c)
        nfails++;
      else 
        nsuccess++;
      ncount++; // Note: Added to prevent infinite loop
    end
    $display("Total Success = %0d, Total Failures = %0d", nsuccess, nfails);
  endtask
endclass

// ==========================================
// 3. OBJECT COPY & MULTIPLE MAILBOXES
// ==========================================

// Shallow Copy Example (Commented so file compiles cleanly)
// Transaction tr1, tr2;
// tr1 = new(1,2,3);
// tr2 = new tr1;
// tr1.display("T1");
// tr2.display("T2");

// Updated Generator (with shallow copy to scoreboard)
class upd_generator;
  int repeat_count;
  mailbox gen2drv;
  mailbox gen2scb;
  
  function new(mailbox gen2drv, mailbox gen2scb, int repeat_count);
    this.repeat_count = repeat_count;
    this.gen2drv = gen2drv;
    this.gen2scb = gen2scb;
  endfunction
  
  task run();
    Transaction trans, trans1;
    int i=1;
    repeat(repeat_count) begin
      trans = new(); // new(1*i, 2*i, 0)
      trans.display("[Generator]");
      gen2drv.put(trans);
      trans1 = new trans; // Shallow copy
      gen2scb.put(trans1);
      i++;
    end
  endtask
endclass

// Updated Scoreboard (receiving from gen and mon)
class upd_scoreboard;
  mailbox mon2scb, gen2scb;
  int repeat_count;
  
  function new(mailbox gen2scb, mailbox mon2scb, int repeat_count);
    this.mon2scb = mon2scb;
    this.gen2scb = gen2scb;
    this.repeat_count = repeat_count;
  endfunction
  
  task run();
    Transaction t_fromdrv, t_frommon;
    int ncount = 0, nsuccess =0, nfails = 0;
    while(ncount<repeat_count) begin
      gen2scb.get(t_fromdrv);
      mon2scb.get(t_frommon);
      if ((t_fromdrv.a+t_fromdrv.b)!=t_frommon.c) 
        nfails++;
      else 
        nsuccess++;
      ncount++;
    end
    $display("Total Success = %0d, Total Failures = %0d", nsuccess, nfails);
  endtask
endclass

// ==========================================
// 4. ENVIRONMENT & TOP LEVEL WRAPPERS
// ==========================================

// Environment Wrapper
// `include "transaction.sv"
// `include "generator.sv"
// `include "driver.sv"
// `include "monitor.sv"
// `include "scoreboard.sv"

class environment;
  mailbox gen2drv, mon2scb, gen2scb;
  upd_generator gen; // using updated generator
  driver drv;
  monitor mon;
  upd_scoreboard scb; // using updated scoreboard
  
  function new(virtual ra_intf rinf, int repeat_count);
    this.gen2drv = new();
    this.mon2scb = new();
    this.gen2scb = new();
    this.gen = new(gen2drv, gen2scb, repeat_count);
    this.drv = new(gen2drv, repeat_count, rinf);
    this.mon = new(mon2scb, repeat_count, rinf);
    this.scb = new(gen2scb, mon2scb, repeat_count);
  endfunction
  
  task run();
    fork
      gen.run();
      drv.run();
      mon.run();
      scb.run();
    join
  endtask;
endclass

// Top Program (Reactive Region)
// `include "environment.sv"
program automatic env_test(ra_intf rinf);
  initial begin
    environment env;
    env = new(rinf, 10);
    env.run();
    $stop;
  end
endprogram

// Top Module (Active Region - DUT & Clock)
// `include "ra_intf.sv"
module tb_top;
  // Clock generator
  bit clk;
  initial begin
    clk = 0;
    forever #20 clk = ~clk;
  end
  
  // Dummy instantiation to show structure
  // ra_intf rinf(clk);
  // radder ra(rinf);
  // env_test ta(rinf);
endmodule

// ==========================================
// 5. MAILBOX SYNCHRONIZATION EXAMPLES
// ==========================================
module mailbox_sync_example;
  // Producer/Consumer Mailbox
  mailbox #(int) mb = new(2); // Bounded mailbox
  
  task producer();
    repeat (5) begin
      int value = $urandom_range(0, 99);
      mb.put(value);
      $display("PUT %0d", value);
    end
  endtask

  task consumer();
    repeat (5) begin
      int value;
      mb.get(value);
      $display("GET %0d", value);
    end
  endtask

  initial fork
    producer();
    consumer();
  join
endmodule

// ==========================================
// 6. FORK-JOIN SYNCHRONIZATION STYLES
// ==========================================

// ---- FORK...JOIN ----
module fork_join;
  initial begin
    fork
      //Process-1
      begin
        $display($time,"\tProcess-1 Started");
        #5;
        $display($time,"\tProcess-1 Finished");
      end
      //Process-2
      begin
        $display($time,"\tProcess-2 Started");
        #20;
        $display($time,"\tProcess-2 Finished");
      end
    join
    $display($time,"\tOutside Fork-Join");
    $finish;
  end
endmodule

module tb_fork_join;
  initial begin
    $display ("[%0t] Main Thread: Fork join going to start", $time);
    fork
      // Thread 1
      #30 $display ("[%0t] Thread1 finished", $time);
      // Thread 2
      begin
        #5 $display ("[%0t] Thread2 ...", $time);
        #10 $display ("[%0t] Thread2 finished", $time);
      end
      // Thread 3
      #20 $display ("[%0t] Thread3 finished", $time);
    join
    $display ("[%0t] Main Thread: Fork join has finished", $time);
  end
endmodule

// Nested Fork...Join
module tb_nested_join;
  initial begin
    $display ("[%0t] Main Thread: Fork join going to start", $time);
    fork
      fork // Thread 1
        #50 $display ("[%0t] Thread1_0 ...", $time);
        #70 $display ("[%0t] Thread1_1 ...", $time);
        begin
          #10 $display ("[%0t] Thread1_2 ...", $time);
          #100 $display ("[%0t] Thread1_2 finished", $time);
        end
      join
      begin // Thread 2
        #5 $display ("[%0t] Thread2 ...", $time);
        #10 $display ("[%0t] Thread2 finished", $time);
      end
      // Thread 3
      #20 $display ("[%0t] Thread3 finished", $time);
    join
    $display ("[%0t] Main Thread: Fork join has finished", $time);
  end
endmodule


// ---- FORK...JOIN_ANY ----
module fork_join_any_example;
  initial begin
    fork
      //Process-1
      begin
        $display($time,"\tProcess-1 Started");
        #5;
        $display($time,"\tProcess-1 Finished");
      end
      //Process-2
      begin
        $display($time,"\tProcess-2 Started");
        #20;
        $display($time,"\tProcess-2 Finished");
      end
    join_any
    $display($time,"\tOutside Fork-Join");
  end
endmodule

module tb_join_any;
  initial begin
    $display ("[%0t] Main Thread: Fork join going to start", $time);
    fork
      print (20, "Thread1_0");
      print (30, "Thread1_1");
      print (10, "Thread2");
    join_any
    $display ("[%0t] Main Thread: Fork join has finished", $time);
  end
  
  task automatic print (int _time, string t_name);
    #(_time) $display ("[%0t] %s", $time, t_name);
  endtask
endmodule

// Nested Fork...Join_Any
module tb_nested_join_any;
  initial begin
    $display ("[%0t] Main Thread: Fork join going to start", $time);
    fork
      fork
        print (20, "Thread1_0");
        print (30, "Thread1_1");
      join_any
      print (10, "Thread2");
    join_any
    $display ("[%0t] Main Thread: Fork join has finished", $time);
  end
  
  task automatic print (int _time, string t_name);
    #(_time) $display ("[%0t] %s", $time, t_name);
  endtask
endmodule


// ---- FORK...JOIN_NONE ----
module fork_join_none;
  initial begin
    fork
      //Process-1
      begin
        $display($time,"\tProcess-1 Started");
        #5;
        $display($time,"\tProcess-1 Finished");
      end
      //Process-2
      begin
        $display($time,"\tProcess-2 Started");
        #20;
        $display($time,"\tProcess-2 Finished");
      end
    join_none
    $display($time,"\tOutside Fork-Join_none");
  end
endmodule

module tb_join_none;
  initial begin
    $display ("[%0t] Main Thread: Fork join going to start", $time);
    fork
      print (20, "Thread1_0");
      print (30, "Thread1_1");
      print (10, "Thread2");
    join_none
    $display ("[%0t] Main Thread: Fork join has finished", $time);
  end
  
  task automatic print (int _time, string t_name);
    #(_time) $display ("[%0t] %s", $time, t_name);
  endtask
endmodule

// Nested Fork...Join_None
module tb_nested_join_none;
  initial begin
    $display ("[%0t] Main Thread: Fork join going to start", $time);
    fork
      begin
        fork
          print (20, "Thread1_0");
          print (30, "Thread1_1");
        join_none
        $display("[%0t] Nested fork has finished", $time);
      end
      print (10, "Thread2");
    join_none
    $display ("[%0t] Main Thread: Fork join has finished", $time);
  end
  
  task automatic print (int _time, string t_name);
    #(_time) $display ("[%0t] %s", $time, t_name);
  endtask
endmodule
