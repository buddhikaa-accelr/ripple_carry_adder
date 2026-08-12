`timescale 1ns/1ps

module tb_rca_4bit_comb;
    logic [3:0] a;
    logic [3:0] b;
    logic       cin;
    logic [3:0] sum;
    logic       cout;

    rca_4bit_comb uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $dumpfile("sim/dump_comb.vcd");
        $dumpvars(0, tb_rca_4bit_comb);

        a   = 4'h0;
        b   = 4'h0;
        cin = 1'b0;
        #10;

        a   = 4'h1;
        b   = 4'h2;
        cin = 1'b0;
        #10;

        a   = 4'h7;
        b   = 4'h8;
        cin = 1'b0;
        #10;

        a   = 4'h9;
        b   = 4'h6;
        cin = 1'b1;
        #10;

        a   = 4'hF;
        b   = 4'hF;
        cin = 1'b1;
        #10;

        a   = 4'h3;
        b   = 4'h4;
        cin = 1'b0;
        #10;

        $display("COMB: a=%h b=%h cin=%b => sum=%h cout=%b", a, b, cin, sum, cout);
        $finish;
    end
endmodule
