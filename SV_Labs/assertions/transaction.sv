class fifo_transaction #(parameter DATA_WIDTH = 8);


    rand bit wr_en;
    rand bit rd_en;
    rand bit [DATA_WIDTH-1:0] din;



    bit [DATA_WIDTH-1:0] dout;

    bit full;
    bit empty;

    bit overflow;
    bit underflow;

    localparam DEPTH = 16;

    bit [$clog2(DEPTH):0] count;



 

    int id;

    static int object_count = 0;




    function new();

        id = object_count++;

        $display("[%0t] Transaction Created ID = %0d",
                  $time,id);

    endfunction


    constraint c_din_even {

        din inside {[0:100]};

        din % 2 == 0;

    }


    constraint c_wr_rd_en {

        (wr_en == 1) -> (rd_en == 0);

        (rd_en == 1) -> (wr_en == 0);

    }


    function void copy(fifo_transaction #(DATA_WIDTH) tr);


        this.wr_en     = tr.wr_en;

        this.rd_en     = tr.rd_en;

        this.din       = tr.din;

        this.dout      = tr.dout;

        this.full      = tr.full;

        this.empty     = tr.empty;

        this.overflow  = tr.overflow;

        this.underflow = tr.underflow;

        this.count     = tr.count;



        this.id        = tr.id;


    endfunction




function void print(string tag="TRANSACTION");

    $display("[%s] ID:%0d | wr_en:%0b | rd_en:%0b | din:%0h | dout:%0h | full:%0b | empty:%0b | overflow:%0b | underflow:%0b | count:%0d",
             tag,id,wr_en,rd_en,din,dout,full,empty,overflow,underflow, count);

endfunction

endclass