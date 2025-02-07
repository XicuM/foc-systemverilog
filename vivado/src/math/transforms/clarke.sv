`include "../../include.svh"

module clarke #(
    type data_t = logic signed [9:0]
)(
    input  data_t a, b,
    output data_t alpha, beta
);

    localparam `DOUBLE(data_t) ONE_OVER_SQRT_3 = `FIXED(1/$sqrt(3.0), $bits(data_t));
    assign alpha = a;
    assign beta = (ONE_OVER_SQRT_3 * (a + (b<<<1))) >>> $bits(data_t);

endmodule