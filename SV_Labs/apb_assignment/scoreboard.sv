class scoreboard #(
    parameter DATA_WIDTH = 32
);


    mailbox #(slave_transaction #(DATA_WIDTH)) mon2scb;


    bit [DATA_WIDTH-1:0] ref_mem [0:255];


    int pass_count = 0;
    int fail_count = 0;

    
    function new(

        mailbox #(slave_transaction #(DATA_WIDTH)) mon2scb
    );
        this.mon2scb = mon2scb;


        for (int i = 0; i < 256; i++) begin
            ref_mem[i] = i[DATA_WIDTH-1:0];
        end
    endfunction



task run();
slave_transaction #(DATA_WIDTH) tr;
bit [DATA_WIDTH-1:0] expected_data;

$display("[%0t] [SCOREBOARD] Starting APB Scoreboard...", $time);

forever begin
    // Get sampled transaction from Monitor
    mon2scb.get(tr);

    //  Process WRITE Operation
    if (tr.pwrite) begin
        ref_mem[tr.paddr] = tr.pwdata;
        $display("[%0t] [SCOREBOARD WRITE] Addr=%0d | Updated Ref Mem Data=%0d", 
                    $time, tr.paddr, tr.pwdata);
    end

    else begin
        expected_data = ref_mem[tr.paddr];

        if (tr.prdata === expected_data) begin
            $display("[%0t] [SCOREBOARD PASS] Addr=%0d | Expected=%0d Got=%0d", 
                        $time, tr.paddr, expected_data, tr.prdata);
            pass_count++;
        end
        else begin
            $display("[%0t] [SCOREBOARD FAIL] Addr=%0d | Expected=%0d Got=%0d", 
                        $time, tr.paddr, expected_data, tr.prdata);
            fail_count++;
        end
    end
end
endtask

endclass