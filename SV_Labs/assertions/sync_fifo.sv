`timescale 1ns / 1ps

module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  wr_en,
    input  logic                  rd_en,

    input  logic [DATA_WIDTH-1:0] din,

    output logic [DATA_WIDTH-1:0] dout,

    output logic                  full,
    output logic                  empty,

    output logic                  overflow,
    output logic                  underflow,

    output logic [ADDR_WIDTH:0]   count
);


logic [DATA_WIDTH-1:0] fifo [0:DEPTH-1];


logic [ADDR_WIDTH:0] wr_ptr;
logic [ADDR_WIDTH:0] rd_ptr;




always_ff @(posedge clk or negedge rst_n) begin

    if (!rst_n) begin

        wr_ptr    <= '0;
        rd_ptr    <= '0;

        dout      <= '0;

        overflow  <= 1'b0;
        underflow <= 1'b0;

    end

    else begin


        // Write pointer update

        if (wr_en && !full) begin

            wr_ptr <= wr_ptr + 1'b1;

        end



        // Read operation

        if (rd_en && !empty) begin

            dout   <= fifo[rd_ptr[ADDR_WIDTH-1:0]];

            rd_ptr <= rd_ptr + 1'b1;

        end



        // Error detection

        overflow  <= wr_en && full;

        underflow <= rd_en && empty;


    end

end




// FIFO Memory Write

always_ff @(posedge clk) begin

    if (wr_en && !full) begin

        fifo[wr_ptr[ADDR_WIDTH-1:0]] <= din;

    end

end




// FIFO Status

assign count = wr_ptr - rd_ptr;

assign empty = (wr_ptr == rd_ptr);


assign full  = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) &&
               (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);




// FIFO Occupancy Count






endmodule