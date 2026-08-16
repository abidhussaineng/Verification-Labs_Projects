class scoreboard #(parameter DATA_WIDTH = 8);

    mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb;

    fifo_transaction #(DATA_WIDTH) tr;

    bit [DATA_WIDTH-1:0] expected_fifo[$];


    function new(mailbox #(fifo_transaction #(DATA_WIDTH)) mon2scb);

        this.mon2scb = mon2scb;

    endfunction

task run();

fifo_transaction #(DATA_WIDTH) tr;

bit [DATA_WIDTH-1:0] expected_data;


forever begin

    mon2scb.get(tr);


    if(tr.wr_en && !tr.full)
    begin
        expected_fifo.push_back(tr.din);
    end


    if(tr.rd_en && !tr.empty)
    begin

        expected_data = expected_fifo.pop_front();



        if(tr.dout === expected_data)

            $display("PASS Expected=%0d Got=%0d",
                      expected_data,
                      tr.dout);

        else

            $display("FAIL Expected=%0d Got=%0d",
                      expected_data,
                      tr.dout);

    end

end

endtask

endclass
