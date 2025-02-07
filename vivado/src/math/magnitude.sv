`include "../include.svh"

module magnitude #(
    type data_t = logic signed [15:0],
    parameter ITERATIONS = 16
)(
    input  data_t x_in, y_in,
    output data_t out
);

    // Precompute the scaling factor
    function static real compute_gain;
        real gain = 1.0;
        for (int i=0; i<ITERATIONS; i++)
            gain *= 1.0 / $sqrt(1.0 + 2.0**(-2*i));
        return gain;
    endfunction
    localparam `DOUBLE(data_t) SCALING_FACTOR = `FIXED(compute_gain(), $bits(data_t));
    
    // Local variables
    data_t x[0:ITERATIONS], y[0:ITERATIONS];
    logic  d[0:ITERATIONS-1];

    // Assign the input values
    assign x[0] = x_in; 
    assign y[0] = y_in;

    // Unrolled CORDIC combinatorial pipeline
    always_comb
        for (int i=0; i<ITERATIONS; i++) begin
            if ((x[i]>0)&&(y[i]>0) || (x[i]<0)&&(y[i]<0)) begin
                x[i+1] = x[i] + (y[i] >>> i);
                y[i+1] = y[i] - (x[i] >>> i);
            end else begin
                x[i+1] = x[i] - (y[i] >>> i);
                y[i+1] = y[i] + (x[i] >>> i);
            end
        end

    // Assign the output value (scaled and absolute value)
    assign out = `ABS(x[ITERATIONS]*SCALING_FACTOR >>> $bits(data_t));
  
endmodule