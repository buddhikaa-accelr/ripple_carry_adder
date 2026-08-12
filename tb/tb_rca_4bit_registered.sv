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

    initial clk = 1'b0;
    // Clock period is 10 time units: toggle every 5.
    // This gives a clean 50% duty cycle for edge-triggered register updates.
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/dump.vcd");
        $dumpvars(0, tb_rca_4bit_registered);

        rst_n = 1'b0;
        a     = 4'h0;
        b     = 4'h0;
        cin   = 1'b0;
        // Hold reset for a little over one clock edge to initialize registers.
        #12;
        rst_n = 1'b1;
        // Wait a short time after de-asserting reset before applying stimulus.
        #3;

        apply_stimulus(4'h0, 4'h0, 1'b0); // All zeros
        apply_stimulus(4'hF, 4'hF, 1'b1); // Maximum carry propagation
        apply_stimulus(4'hA, 4'h5, 1'b0); // Alternating bits
        apply_stimulus(4'hF, 4'h0, 1'b1); // Carry chain test

        $finish;
    end

    // Task to apply stimulus to the inputs and wait for the registered outputs to update.
    task automatic apply_stimulus(logic [3:0] a_i, logic [3:0] b_i, logic cin_i);
        begin
            a   = a_i;
            b   = b_i;
            cin = cin_i;
            // Wait for the next rising edge so the registered outputs capture the new inputs.
            @(posedge clk);
            // Small settle time after the clock edge for waveform display / output propagation.
            #1;
            $display("time=%0t a=%h b=%h cin=%b | sum_int=%h cout_int=%b | sum=%h cout=%b",
                $time, a, b, cin, sum_int, cout_int, sum, cout);
        end
    endtask
endmodule
