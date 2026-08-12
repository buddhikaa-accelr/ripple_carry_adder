module rca_4bit_registered (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [3:0]  a,
    input  logic [3:0]  b,
    input  logic        cin,
    output logic [3:0]  sum,
    output logic        cout,
    output logic [3:0]  sum_int,
    output logic        cout_int
);
    logic c1, c2, c3;

    full_adder fa0 (.a(a[0]), .b(b[0]), .cin(cin), .sum(sum_int[0]), .cout(c1));
    full_adder fa1 (.a(a[1]), .b(b[1]), .cin(c1), .sum(sum_int[1]), .cout(c2));
    full_adder fa2 (.a(a[2]), .b(b[2]), .cin(c2), .sum(sum_int[2]), .cout(c3));
    full_adder fa3 (.a(a[3]), .b(b[3]), .cin(c3), .sum(sum_int[3]), .cout(cout_int));

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sum  <= 4'b0;
            cout <= 1'b0;
        end else begin
            sum  <= sum_int;
            cout <= cout_int;
        end
    end
endmodule
