`include "../../include.svh"

module cordic_rotation #(
    type data_t = logic signed [15:0],
    type angle_t = logic signed [8:0],
    parameter ITERATIONS = 11
)(
    input   data_t x_in, y_in,
    input  angle_t z_in,
    output  data_t x_out, y_out,
    output angle_t z_out
);
    
    // Precompute the scaling factor
    function automatic real compute_gain;
        real gain = 1.0;
        for (int i=0; i<ITERATIONS; i++)
            gain *= 1.0 / $sqrt(1.0 + 2.0**(-2*i));
        return gain;
    endfunction
    localparam `DOUBLE(data_t) SCALING_FACTOR = `FIXED(compute_gain(), $bits(data_t));
    
    // Precomputed atan(2^-i) lookup table
    angle_t ATAN_TABLE [0:ITERATIONS-1];
    initial for (int i=0; i<ITERATIONS; i++)
        ATAN_TABLE[i] = `FIXED(
            $atan(2.0**(-i))/3.141592653589793,
            $bits(angle_t)-1
        );

    // Intermediate values
    data_t x[0:ITERATIONS], y[0:ITERATIONS];
    angle_t z[0:ITERATIONS];

    prerotation #(data_t) prerotation (
        .x_in(x_in),  .y_in(y_in),  .z_in(z_in),
        .x_out(x[0]), .y_out(y[0]), .z_out(z[0])
    );

    // Unrolled CORDIC combinatorial pipeline
    always_comb
        for (int i=0; i<ITERATIONS; i++) begin
            if (z[i] > 0) begin
                x[i+1] = x[i] - (y[i] >>> i);
                y[i+1] = y[i] + (x[i] >>> i);
                z[i+1] = z[i] - ATAN_TABLE[i];
            end else begin
                x[i+1] = x[i] + (y[i] >>> i);
                y[i+1] = y[i] - (x[i] >>> i);
                z[i+1] = z[i] + ATAN_TABLE[i];
            end
        end

    // Output values
    assign x_out = x[ITERATIONS]*SCALING_FACTOR >>> $bits(data_t);
    assign y_out = y[ITERATIONS]*SCALING_FACTOR >>> $bits(data_t);
    assign z_out = z[ITERATIONS];

endmodule