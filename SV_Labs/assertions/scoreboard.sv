class scoreboard #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
);

    // Mailbox handle to receive sampled transactions from Monitor
    mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb;

    // Golden reference queue model for FIFO storage
    bit [DATA_WIDTH-1:0] expected_fifo[$];


    function new(
        mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb
    );

        this.mon2scb = mon2scb;

    endfunction


task run();

fifo_transaction #(DATA_WIDTH) tr;
bit [DATA_WIDTH-1:0] expected_data;

forever begin

    // Get transaction from Monitor
    mon2scb.get(tr);


    //  Push on WRITE
    if (tr.wr_en) begin

        expected_fifo.push_back(tr.din);

        $display("[SCOREBOARD] WRITE: Expected FIFO = %0h", tr.din);

    end


    //  Pop and compare on READ
    if (tr.rd_en) begin

        expected_data = expected_fifo.pop_front();

        if (tr.dout === expected_data) begin

            $display("[SCOREBOARD PASS] Expected=%0h Got=%0h",expected_data,tr.dout);

        end
        else begin

            $display("[SCOREBOARD FAIL] Expected=%0h Got=%0h", expected_data,tr.dout);

        end

    end

end

endtask

endclass