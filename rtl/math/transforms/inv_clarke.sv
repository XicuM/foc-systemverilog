`include "../../macros.svh"

module inv_clarke #(
    type data_t = logic signed [9:0]
)(
    input  data_t alpha, beta,
    output data_t a, b, c
);

    localparam `DOUBLE(data_t) SQRT_3 = `FIXED($sqrt(3), $bits(data_t));
    `DOUBLE(data_t) temp;

    assign a = alpha;
    assign temp = beta*SQRT_3 >>> ($bits(data_t)+1);
    assign b =   temp - (alpha >>> 1);
    assign c = - temp - (alpha >>> 1);

endmodule