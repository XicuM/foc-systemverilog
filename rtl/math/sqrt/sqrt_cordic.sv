`include "../../macros.svh"

module sqrt #(
    type input_t = logic signed [9:0],
    type output_t = logic signed [9:0],
    parameter INPUT_F = 2,
    parameter OUTPUT_F = 2,
    parameter ITERATIONS = 8
)(
    input input_t i,
    output output_t o
);

    input_t x[0:ITERATIONS], y[0:ITERATIONS];
    
    // Precompute the scaling factor
    function automatic real compute_gain();
        real gain = 1.0;
        for (int j=1; j<ITERATIONS+1; j++)
            gain *= 1.0/$sqrt(1.0 - 2.0**(-2*j));
        return gain;
    endfunction
    localparam input_t SCALING_FACTOR = `FIXED(compute_gain(), OUTPUT_F);

    localparam output_t a = 1 << (2*(OUTPUT_F+1));
    // localparam output_t b = 1 << (2*(OUTPUT_F+1));
    always_comb begin //if (i <= (1 << (2*($bits(data_t)-5)))) begin
        x[0] = i + a;
        y[0] = i - a;
        o = (x[ITERATIONS] >>> (OUTPUT_F+1+1)) * SCALING_FACTOR >>> OUTPUT_F;
    // end else begin
    //     x[0] = i + b;
    //     y[0] = i - b;
    //     o = (x[ITERATIONS] >>> $bits(data_t)) * SCALING_FACTOR >>> F_BITS; 
    end

    // Unrolled CORDIC algorithm
    always_comb for (int j=0; j<ITERATIONS; j++)
        if (y[j] < 0) begin
            x[j+1] = x[j] + (y[j] >>> (j+1));
            y[j+1] = y[j] + (x[j] >>> (j+1));
        end else begin
            x[j+1] = x[j] - (y[j] >>> (j+1));
            y[j+1] = y[j] - (x[j] >>> (j+1));
        end

endmodule