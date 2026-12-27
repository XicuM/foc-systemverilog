`include "../../macros.svh"
`include "../foc.svh"
`include "../ctrl/pi_controller.sv"

module current_observer #(
    parameter real K_P = 0.1, // Proportional gain
    parameter real K_I = 0.01 // Integral gain
)(
    input logic clk_i, nrst_i, en_i,
    input current::t i_a, i_b,
    output angle::t theta
);

    angle::t   phase;
    current::t i_a_delayed, i_b_delayed;

    // Delay elements for phase detector
    always_ff @(posedge clk_i) begin
        if (!nrst_i) begin
            i_a_delayed <= 0;
            i_b_delayed <= 0;
        end else if (en_i) begin
            i_a_delayed <= i_a;
            i_b_delayed <= i_b;
        end
    end

    // Phase detector
    pi_controller #(
        .input_t    (`DOUBLE(current::t)),
        .output_t   (angle::t),
        .P          (1),
        .I          (1),
        .INPUT_F    (8),
        .OUTPUT_F   (4),
        .ANTIWINDUP (0)
    ) pi_inst (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .r          (i_a * i_b_delayed),
        .y          (i_b * i_a_delayed),
        .kp         (K_P),
        .ki         (K_I),
        .kaw        (),
        .u_sat      (),
        .u          (phase)
    );

    // Add phase to theta (not sure if this is correct)
    always_ff @(posedge clk_i)
        if (!nrst_i)   theta <= 0;
        else if (en_i) theta <= theta + phase;

endmodule