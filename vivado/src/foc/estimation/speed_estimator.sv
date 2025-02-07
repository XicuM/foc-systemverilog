`include "../../include.svh"

module speed_estimator #(
    // TODO: change by the appropiate type
    parameter freq::t F_SAMPLE = 10'd1000000
)(
    input  logic    clk_i, en_i, nrst_i,
    input  angle::t theta_in,
    output angle::t theta_out,
    output speed::t w_out
);

    angle::t theta_prev;
    speed::t w_out_reg;

    always_ff @(posedge clk_i)
        if (!nrst_i) begin
            theta_prev <= 0;
            w_out_reg <= 0;
        end else if (en_i) begin
            theta_prev <= theta_in;
            w_out_reg <= ((theta_in-theta_prev)*F_SAMPLE) 
                >>> (angle::F + freq::F - speed::F);
        end

    assign w_out = w_out_reg;

endmodule

// PLL description
// // Internal signals
// logic signed [NUM_BITS-1:0] phase_error;           // Phase error signal
// logic signed [NUM_BITS+PHASE_FILTER_BITS-1:0] loop_filter; // Loop filter output
// logic [NUM_BITS-1:0] nco_phase;                   // NCO-generated phase

// // Phase Detector: Calculate phase error
// always_ff @(posedge clk or posedge reset) begin
//     if (reset) begin
//         phase_error <= 0;
//     end else begin
//         // Calculate phase error as the difference between input and NCO phase
//         phase_error <= angle_in - nco_phase;
//     end
// end

// // Loop Filter: Accumulate phase error with gain
// always_ff @(posedge clk or posedge reset) begin
//     if (reset) begin
//         loop_filter <= 0;
//     end else begin
//         // Simple proportional-integral loop filter
//         loop_filter <= loop_filter + (phase_error <<< LOOP_GAIN);
//     end
// end

// // Numerically Controlled Oscillator (NCO): Generate smoothed phase
// always_ff @(posedge clk or posedge reset) begin
//     if (reset) begin
//         nco_phase <= 0;
//     end else begin
//         // Increment NCO phase based on the loop filter output
//         nco_phase <= nco_phase + loop_filter[NUM_BITS+PHASE_FILTER_BITS-1:PHASE_FILTER_BITS];
//     end
// end

// // Output filtered angle
// assign angle_out = nco_phase;
