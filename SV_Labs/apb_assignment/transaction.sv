class slave_transaction #(parameter DATA_WIDTH = 32);



  int tr_id;
  static int tr_count = 0; 

  rand bit [DATA_WIDTH-1:0] paddr;
  rand bit                  pwrite;
  rand bit [DATA_WIDTH-1:0] pwdata;

  bit [DATA_WIDTH-1:0] prdata;

  function new();
    tr_count++;
    tr_id = tr_count;
  endfunction

  constraint c_addr_range {
    paddr >= 0;
    paddr <= 255;
  }

  function void display(string name = "Transaction");
    if (pwrite)
      $display("[%s | ID: %0d] WRITE | Address: %0d | Write Data: %0d", name, tr_id, paddr, pwdata);
    else 
      $display("[%s | ID: %0d] READ  | Address: %0d | Read Data:  %0d", name, tr_id, paddr, prdata);
  endfunction



endclass