`timescale 1ns/1ps

module fifo #(parameter DEPTH = 8, WIDTH = 32) (
  input logic clk,
  input logic rst_n,
  input bit [WIDTH-1:0] data_in,   
  input bit wr_en,
  input bit rd_en,
  output logic [WIDTH-1:0] data_out,  
  output bit full,
  output bit empty
);
  
  logic [WIDTH-1:0] mem [DEPTH];
  int wr_ptr, rd_ptr, count;
  
  assign full = (count == DEPTH);
  assign empty = (count == 0);
  
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr <= 0; 
      rd_ptr <= 0; 
      count <= 0;
      data_out <= 0; 
    end else begin
      // Write Logic
      if (wr_en && !full) begin
        mem[wr_ptr] <= data_in;
        wr_ptr <= (wr_ptr + 1) % DEPTH;
        count <= count + 1;
      end
      
      // Read Logic
      if (rd_en && !empty) begin
        data_out <= mem[rd_ptr];  
        rd_ptr <= (rd_ptr + 1) % DEPTH;
        count <= count - 1;
      end
    end
  end
endmodule