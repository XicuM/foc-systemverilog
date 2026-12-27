`ifndef FLOAT_SVH
`define FLOAT_SVH

typedef logic [31:0] float_t;

// Floating point as defined by IEEE 754
union {
    float_t value;
    struct packed {
        logic sign;
        logic [7:0] exponent;
        logic [22:0] mantissa;
    } members;
} fp;

`endif