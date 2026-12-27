`include "float.svh"

module float_to_fixed #(
    parameter N_BITS = 16,
    parameter F_BITS = 4,
    type fixed_t = logic signed [N_BITS-1:0]
)(
    input  float_t float_i,
    output fixed_t fixed_o
);

    // Local variables
    logic [23:0] mantissa;
    logic signed [9:0] scale_factor;
    fixed_t fixed_value;

    // Assign the real value to the union's value
    assign fp.value = float_i;

    // Extract the mantissa and sign
    assign mantissa = {1'b1, fp.members.mantissa}; // Add the implicit 1

    // Shift the mantissa based on the exponent
    assign scale_factor = fp.members.exponent + (F_BITS-'d128);
    assign fixed_value = scale_factor>0?
        mantissa >> scale_factor : mantissa << -scale_factor;

    // Assign the sign
    assign fixed_o = fp.members.sign? -fixed_value : fixed_value;

endmodule