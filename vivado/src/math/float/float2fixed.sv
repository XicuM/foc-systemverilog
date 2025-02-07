`include "float.svh"

module float2fixed #(
    type fixed_t = logic signed [15:0],
    parameter FRACTIONAL_BITS = 8
)(
    input  logic [31:0] in,
    output fixed_t out
);

    // Local variables
    logic sign;
    logic [23:0] mantissa;
    logic unsigned [9:0] scale_factor;
    fixed_t fixed_value;

    // Assign the real value to the union's value
    assign fp.value = in;

    // Extract the mantissa and sign
    assign mantissa = fp.fields.mantissa | (1<<23); // Add the implicit 1

    // Shift the mantissa based on the exponent
    assign scale_factor = fp.fields.exponent + (FRACTIONAL_BITS-127);
    assign out = (scale_factor[9]) ?
        mantissa << scale_factor : mantissa >>> -scale_factor;

    // Assign the sign
    assign out = (fp.fields.sign) ? -fixed_value : fixed_value;

endmodule