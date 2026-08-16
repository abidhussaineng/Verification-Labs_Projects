import typedefs::*; 

module alu_test;

    timeunit 1ns;
    timeprecision 1ps;


    logic clk;
    logic [7:0] accum;
    logic [7:0] data;
    opcode_t opcode;
    logic [7:0] out;
    logic zero;


    int error_count = 0;


    alu dut (
        .clk(clk),
        .accum(accum),
        .data(data),
        .opcode(opcode),
        .out(out),
        .zero(zero)
    );


    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Task: apply_op

    task apply_op ( 
        input logic [7:0] a,
        input logic [7:0] b,
        input opcode_t op, 
        input logic debug = 0
    );
        accum  = a;
        data   = b;
        opcode = op;

        if (debug) begin
            $display("[%0t] APPLIED: accum (a) = %0h, data (b) = %0h, opcode = %0s", 
                     $time, a, b, op.name());
        end
    endtask

    // Task: check_result

    task check_result (
        input logic [7:0] expected_out,
        input logic debug = 0
    );
        logic expected_zero;


        @(negedge clk);
        #1; 
        
        expected_zero = (accum == 8'd0);

        if (zero !== expected_zero) begin
            error_count++;
            $display("[%0t] ERROR: zero = %0b, expected = %0b", $time, zero, expected_zero);
        end


        if (out !== expected_out) begin
            error_count++;
            $display("[%0t] ERROR: out = %0h, expected = %0h", $time, out, expected_out);
        end


        if (debug) begin
            $display("[%0t] CHECKED: out = %0h (Exp: %0h), zero = %0b (Exp: %0b)\n", 
                     $time, out, expected_out, zero, expected_zero);
        end
    endtask

    // 5. Void Function: printstatus

    function void printstatus(input int status);
        if (status == 0) begin
            $display("========================================");
            $display("   TEST PASSED - Total Errors: %0d", status);
            $display("========================================");
        end else begin
            $display("========================================");
            $display("   TEST FAILED - Total Errors: %0d", status);
            $display("========================================");
        end
    endfunction

    // 4. Randomized Test Initial Block
    initial begin
        logic [7:0] rand_a;
        logic [7:0] rand_b;
        opcode_t rand_op;
        logic [7:0] expected_val;

        $display("Starting ALU Randomized Testbench...");


        accum  = 8'd0;
        data   = 8'd0;
        opcode = HLT;
        
        #10;


        for (int i = 0; i < 50; i++) begin
            
            rand_a = $urandom();
            rand_b = $urandom();
            

            if (!$cast(rand_op, $urandom_range(0, 7))) 
	
	    begin
                rand_op = ADD;
            end


            case (rand_op)
                HLT: expected_val = rand_a;
                SKZ: expected_val = rand_a;
                ADD: expected_val = rand_b + rand_a;
                AND: expected_val = rand_b & rand_a;
                XOR: expected_val = rand_b ^ rand_a;
                LDA: expected_val = rand_b;
                STO: expected_val = rand_a;
                JMP: expected_val = rand_a;
                default: expected_val = rand_a;
            endcase


            @(posedge clk);
            

            apply_op(
                .a(rand_a), 
                .b(rand_b), 
                .op(rand_op), 
                .debug(1)
            );
            

            check_result(
                .expected_out(expected_val), 
                .debug(1)
            );
        end


        printstatus(.status(error_count));

        $finish;
    end

endmodule
