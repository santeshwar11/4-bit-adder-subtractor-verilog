//------------------------------------------------------------------
// 4-bit Adder/Subtractor (two's complement) with overflow flag
//   sub = 0 : result = A + B
//   sub = 1 : result = A - B  = A + (~B) + 1
//------------------------------------------------------------------
module full_adder (
    input  a, b, cin,
    output sum, cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

module adder_subtractor_4bit (
    input  [3:0] A,
    input  [3:0] B,
    input        sub,       // 0 = add, 1 = subtract
    output [3:0] result,
    output       cout,      // carry out (for subtract: 1 = no borrow, i.e. A >= B unsigned)
    output       overflow   // signed (two's complement) overflow
);
    wire [3:0] b_x;         // B conditionally inverted
    wire       c1, c2, c3;  // internal carries

    assign b_x = B ^ {4{sub}};   // XOR each bit of B with sub

    // Ripple-carry chain; sub is the initial carry-in (+1 for two's complement)
    full_adder fa0 (A[0], b_x[0], sub, result[0], c1);
    full_adder fa1 (A[1], b_x[1], c1,  result[1], c2);
    full_adder fa2 (A[2], b_x[2], c2,  result[2], c3);
    full_adder fa3 (A[3], b_x[3], c3,  result[3], cout);

    // Overflow = carry into MSB XOR carry out of MSB
    assign overflow = c3 ^ cout;
endmodule