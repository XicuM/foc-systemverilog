`ifndef FLOAT_SVH
`define FLOAT_SVH

// Floating point as defined by IEEE 754
    union {
        logic [31:0] value;
        struct packed {
            logic sign;
            logic [7:0] exponent;
            logic [22:0] mantissa;
        } fields;
    } fp;

`endif