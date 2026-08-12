`timescale 1ns/1ps

module tb_rca_4bit_registered;
    logic clk;
    logic rst_n;
    logic [3:0] a;
    logic [3:0] b;
    logic       cin;
    logic [3:0] sum;
    logic       cout;
    logic [3:0] sum_int;
    logic       cout_int;

    int unsigned check_count = 0;
    int unsigned error_count = 0;

    rca_4bit_registered uut (
        .clk(clk),
        .rst_n(rst_n),
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout),
        .sum_int(sum_int),
        .cout_int(cout_int)
    );

    // Golden combinational model, computed independently from the primary
    // inputs (not from the DUT's internal nets) so it also catches bugs in
    // the DUT's own adder chain, not just its register stage.
    wire [4:0] golden_full     = {1'b0, a} + {1'b0, b} + cin;
    wire [3:0] golden_sum_int  = golden_full[3:0];
    wire       golden_cout_int = golden_full[4];

    // Golden registered stage, mirroring the DUT's own reset/clocking
    // behavior so the check also exercises the register, not just the adder.
    logic [3:0] golden_sum;
    logic       golden_cout;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            golden_sum  <= 4'b0;
            golden_cout <= 1'b0;
        end else begin
            golden_sum  <= golden_sum_int;
            golden_cout <= golden_cout_int;
        end
    end

    initial clk = 1'b0;
    // Clock period is 10 time units: toggle every 5.
    // This gives a clean 50% duty cycle for edge-triggered register updates.
    always #5 clk = ~clk;

    initial begin
        rst_n = 1'b0;
        a     = 4'h0;
        b     = 4'h0;
        cin   = 1'b0;

        // Hold reset across a real clock edge instead of a #12 wired delay -
        // this guarantees the DUT's always_ff actually samples rst_n=0.
        @(negedge clk);
        @(posedge clk);

        // De-assert reset on negedge with a non-blocking assignment, so it's
        // stable a full half-cycle before the DUT's next posedge samples it -
        // no #3 wired delay needed.
        @(negedge clk);
        rst_n <= 1'b1;

        apply_stimulus(4'h0, 4'h0, 1'b0); // All zeros
        apply_stimulus(4'hF, 4'hF, 1'b1); // Maximum carry propagation
        apply_stimulus(4'hA, 4'h5, 1'b0); // Alternating bits
        apply_stimulus(4'hF, 4'h0, 1'b1); // Carry chain test

        report_results();
        $finish;
    end

    // Task to apply stimulus to the inputs and wait for the registered
    // outputs to update, then self-check both the combinational and
    // registered outputs against the independent golden model.
    task automatic apply_stimulus(logic [3:0] a_i, logic [3:0] b_i, logic cin_i);
        begin
            // Drive on negedge with <= instead of on posedge with = : this
            // gives the new inputs a full half-cycle to settle before the
            // DUT's always_ff samples them on the next posedge - no race
            // with the DUT, so no #1 settle-time fudge is needed here.
            @(negedge clk);
            a   <= a_i;
            b   <= b_i;
            cin <= cin_i;
            // Wait for the next rising edge so the registered outputs capture the new inputs.
            @(posedge clk);
            

            // Small settle time after the clock edge for waveform display / output propagation.
            check_count++;
            // Compare the DUT's combinational and registered outputs against the golden model.
            if (sum_int !== golden_sum_int || cout_int !== golden_cout_int) begin
                error_count++;
                $error("time=%0t COMB mismatch: a=%h b=%h cin=%b | got sum_int=%h cout_int=%b, expected sum_int=%h cout_int=%b",
                    $time, a, b, cin, sum_int, cout_int, golden_sum_int, golden_cout_int);
            end
            // Compare the DUT's registered outputs against the golden model.
            if (sum !== golden_sum || cout !== golden_cout) begin
                error_count++;
                $error("time=%0t REG mismatch: a=%h b=%h cin=%b | got sum=%h cout=%b, expected sum=%h cout=%b",
                    $time, a, b, cin, sum, cout, golden_sum, golden_cout);
            end
            // Display the current state of the DUT's inputs and outputs for waveform inspection.
            $display("time=%0t a=%h b=%h cin=%b | sum_int=%h cout_int=%b | sum=%h cout=%b",
                $time, a, b, cin, sum_int, cout_int, sum, cout);
        end
    endtask

    task automatic report_results();
        begin
            $display("----------------------------------------------------");
            if (error_count == 0)
                $display("TB PASSED: %0d checks, 0 errors", check_count);
            else
                $display("TB FAILED: %0d checks, %0d errors", check_count, error_count);
            $display("----------------------------------------------------");
        end
    endtask
endmodule
