`timescale 1ns/1ps

module assertion_checker #(
    parameter DEPTH = 16
)(
    fifo_if vif 
);



property p_range_safety;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.count >= 0) && (vif.count <= DEPTH);
    endproperty

    a_range_safety: assert property (p_range_safety)
    else $error("[ERROR SVA_1] Range out of bounds. count=%0d", vif.count);


// // flag consistency 


property p_flag_empty;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.count == 0) |-> vif.empty;
    endproperty

    a_flag_empty: assert property (p_flag_empty)
    else $error("[ERROR SVA_2a] Count is 0 but empty flag is not set. count=%0d, empty=%0b", vif.count, vif.empty);



    property p_flag_full;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.count == DEPTH) |-> vif.full;
    endproperty

    a_flag_full: assert property (p_flag_full)
    else $error("[ERROR SVA_2b] Count is DEPTH but full flag is not set. count=%0d, full=%0b", vif.count, vif.full);

// full and empty matual exclusion

    property p_mutual_exclusion;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        !(vif.full && vif.empty);
    endproperty

    a_mutual_exclusion: assert property (p_mutual_exclusion)
    else $error("[ERROR SVA_3] Full and Empty asserted simultaneously.");

// reset behaviour 
    property p_reset_behavior;
        @(posedge vif.clk) 

        (!vif.rst_n) |-> (vif.count == 0 && vif.empty == 1'b1 && vif.full == 1'b0 && vif.overflow == 1'b0 && vif.underflow == 1'b0);
    endproperty

    a_reset_behavior: assert property (p_reset_behavior)
    else $error("[ERROR SVA_4] Reset did not properly clear all status signals.");

    // Legal Write
    // Rule: Accepted write-only changes count by exactly +1.
   
    property p_legal_write;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.wr_en && !vif.rd_en && !vif.full) |=> (vif.count == $past(vif.count) + 1'b1);
    endproperty

    a_legal_write: assert property (p_legal_write)
    else $error("[ERROR SVA_5] Write operation did not increment count correctly.");


    // Legal Read
    // Rule: Accepted read-only changes count by exactly -1.
    
    property p_legal_read;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.rd_en && !vif.wr_en && !vif.empty) |=> (vif.count == $past(vif.count) - 1'b1);
    endproperty

    a_legal_read: assert property (p_legal_read)
    else $error("[ERROR SVA_6] Read operation did not decrement count correctly.");


    // Rule: Accepted read/write preserves occupancy.

    property p_simultaneous_rw;


        @(posedge vif.clk) disable iff (!vif.rst_n)

        (vif.wr_en && vif.rd_en && !vif.full && !vif.empty) |=> (vif.count == $past(vif.count));
    endproperty

    a_simultaneous_rw: assert property (p_simultaneous_rw)
    else $error("[ERROR SVA_7] Simultaneous R/W altered the count.");


    //  Idle
    // Rule: No accepted operation preserves occupancy.
    
    property p_idle;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (!vif.wr_en && !vif.rd_en) |=> (vif.count == $past(vif.count));
    endproperty

    a_idle: assert property (p_idle)
    else $error("[ERROR SVA_8] Count changed while FIFO was idle.");




    // Blocked Write
    // Rule: Write while full does not increase occupancy or corrupt state.

    property p_blocked_write;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.wr_en && vif.full && !vif.rd_en) |=> (vif.count == $past(vif.count) && vif.full);
    endproperty

    a_blocked_write: assert property (p_blocked_write)
    else $error("[ERROR SVA_9] Write to full FIFO corrupted count or full state.");


    // Blocked Read
    // Rule: Read while empty does not decrease occupancy.
    property p_blocked_read;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.rd_en && vif.empty && !vif.wr_en) |=> (vif.count == $past(vif.count) && vif.empty);
    endproperty

    a_blocked_read: assert property (p_blocked_read)
    else $error("[ERROR SVA_10] Read from empty FIFO corrupted count or empty state.");


    
    // Overflow Indication
    // Rule: Blocked write produces the specified overflow pulse.
    
    property p_overflow_pulse;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.wr_en && vif.full && !vif.rd_en) |=> vif.overflow;
    endproperty

    a_overflow_pulse: assert property (p_overflow_pulse)
    else $error("[ERROR SVA_11] Overflow pulse missing after blocked write.");


    // Underflow Indication
    // Rule: Blocked read produces the specified underflow pulse.

    property p_underflow_pulse;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (vif.rd_en && vif.empty && !vif.wr_en) |=> vif.underflow;
    endproperty

    a_underflow_pulse: assert property (p_underflow_pulse)
    else $error("[ERROR SVA_12] Underflow pulse missing after blocked read.");


    // No False Errors
    // Rule: Legal operations do not produce false overflow or underflow.

    property p_no_false_overflow;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        !(vif.wr_en && vif.full) |=> !vif.overflow;
    endproperty

    a_no_false_overflow: assert property (p_no_false_overflow)
    else $error("[ERROR SVA_13a] False overflow asserted.");

    property p_no_false_underflow;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        !(vif.rd_en && vif.empty) |=> !vif.underflow;
    endproperty

    a_no_false_underflow: assert property (p_no_false_underflow)
    else $error("[ERROR SVA_13b] False underflow asserted.");


    // Known Signals


    property p_known_signals;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        !$isunknown({vif.count, vif.empty, vif.full, vif.overflow, vif.underflow});
    endproperty

    a_known_signals: assert property (p_known_signals)
    else $error("[ERROR SVA_14] X or Z detected on FIFO control signals.");


    
    // Output Behavior
    // Rule: dout changes only according to documented FIFO read behavior.

    property p_data_out_stable;
        @(posedge vif.clk) disable iff (!vif.rst_n)
        (!$past(vif.rd_en) || $past(vif.empty)) |-> (vif.dout == $past(vif.dout));
    endproperty

    a_data_out_stable: assert property (p_data_out_stable)
    else $error("[ERROR SVA_15] dout changed without a valid read operation.");






endmodule
