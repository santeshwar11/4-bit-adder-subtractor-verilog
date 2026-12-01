`timescale 1ns/1ps
//------------------------------------------------------------------
// Self-checking exhaustive testbench: all 16 x 16 x 2 = 512 cases
//------------------------------------------------------------------
module adder_subtractor_4bit_tb;
    reg  [3:0] A, B;
    reg        sub;
    wire [3:0] result;
    wire       cout, overflow;

    adder_subtractor_4bit dut (
        .A(A), .B(B), .sub(sub),
        .result(result), .cout(cout), .overflow(overflow)
    );

    // Reference model
    reg signed [5:0] exp_full;
    reg        [4:0] exp_c5;
    reg        [3:0] exp_result;
    reg              exp_ovf, exp_cout;

    integer i, j, k;
    integer errors, tests;

    initial begin
        $dumpfile("adder_subtractor_4bit.vcd");
        $dumpvars(0, adder_subtractor_4bit_tb);

        errors = 0;
        tests  = 0;

        for (k = 0; k < 2; k = k + 1)
            for (i = 0; i < 16; i = i + 1)
                for (j = 0; j < 16; j = j + 1) begin
                    sub = k[0];
                    A   = i[3:0];
                    B   = j[3:0];
                    #5;

                    // expected values
                    if (sub) begin
                        exp_full = $signed(A) - $signed(B);
                        exp_c5   = {1'b0, A} + {1'b0, ~B} + 5'd1;
                    end else begin
                        exp_full = $signed(A) + $signed(B);
                        exp_c5   = {1'b0, A} + {1'b0, B};
                    end
                    exp_result = exp_full[3:0];
                    exp_cout   = exp_c5[4];
                    exp_ovf    = (exp_full > 6'sd7) || (exp_full < -6'sd8);

                    tests = tests + 1;
                    if (result !== exp_result || cout !== exp_cout || overflow !== exp_ovf) begin
                        errors = errors + 1;
                        $display("FAIL: %s A=%0d B=%0d | got R=%0d C=%b V=%b | exp R=%0d C=%b V=%b",
                                 sub ? "SUB" : "ADD", $signed(A), $signed(B),
                                 $signed(result), cout, overflow,
                                 $signed(exp_result), exp_cout, exp_ovf);
                    end
                end

        // A few readable directed examples
        $display("---- Directed examples ----");
        sub = 0; A = 4'd5;  B = 4'd3;  #5 $display("ADD  5 + 3 = %0d  ovf=%b (expect 8 wraps to -8, ovf=1)", $signed(result), overflow);
        sub = 0; A = 4'd2;  B = 4'd3;  #5 $display("ADD  2 + 3 = %0d  ovf=%b (expect 5, ovf=0)",  $signed(result), overflow);
        sub = 1; A = 4'd7;  B = 4'hF;  #5 $display("SUB  7 - (-1) = %0d ovf=%b (expect -8, ovf=1)", $signed(result), overflow);
        sub = 1; A = 4'd3;  B = 4'd5;  #5 $display("SUB  3 - 5 = %0d  ovf=%b (expect -2, ovf=0)", $signed(result), overflow);
        sub = 1; A = 4'h8;  B = 4'd1;  #5 $display("SUB -8 - 1 = %0d  ovf=%b (expect 7, ovf=1)",  $signed(result), overflow);

        $display("---------------------------");
        if (errors == 0) $display("PASS: all %0d tests passed.", tests);
        else             $display("FAIL: %0d of %0d tests failed.", errors, tests);
        $finish;
    end
endmodule