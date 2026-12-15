// A shift by a constant inside a larger expression (hif-backend#108).
//
// verilog2hif widens the shifted operand to the 32 bits of the constant count,
// shifts, and narrows the result back. hif2verilog printed the narrowing as a
// part-select of the parenthesised shift, `({24'b0, s} >>> 32'b1)[7:0]`, which is
// not Verilog and stops the simulator at a syntax error. One output per place
// the shift can sit:
//
//   sum      operand of an addition with an unsigned operand: unsigned context,
//            so s is zero-extended and the shift is logical
//   negated  operand of a negation into a signed output: signed context, so the
//            shift is arithmetic
//   chosen   one arm of a conditional against an unsigned arm
//   joined   element of a concatenation: self-determined, the shift is 4 bits
//   counted  shifted by a count that is not a constant
//   by5      constant count written as a sized literal
//   many     two shifts and an unsigned operand in one sum
module constant_shift_operands(
    input  [7:0] a,
    input  signed [7:0] s,
    input  [3:0] n,
    input  signed [3:0] t,
    input  [3:0] u,
    output [7:0] sum,
    output signed [7:0] negated,
    output [7:0] chosen,
    output [7:0] joined,
    output [3:0] counted,
    output [7:0] by5,
    output [7:0] many
);
    assign sum     = a + (s >>> 1);
    assign negated = -(s >>> 1);
    assign chosen  = n[0] ? (s >>> 1) : (a >> 1);
    assign joined  = {(t >>> 1), u};
    assign counted = (t >>> {n[2:0], u}) + u;
    assign by5     = (s >>> 32'd5) + a;
    assign many    = (s >>> n[2:0]) + (t >>> 1) + u;
endmodule
