`include "../include.svh"
`include "../math/transforms/cordic_rotation.sv"

module foc (
    input  logic       clk_i,
    input  voltage::t  v_dc,
    input  torque::t   torq_ref,
    input  angle::t    theta,
    input  speed::t    w_ref,
    input  current::t  i_a, i_b,
    output logic [5:0] gates = 6'b000000
);

    // -----------------------------------------------------------------
    // Signals

    current::t i_alpha, i_beta, i_d, i_q;
    voltage::t v_alpha, v_beta, v_d, v_q;
    speed::t   w;

    // -----------------------------------------------------------------
    // Speed estimation

    speed_estimator speed_estimator_inst (
        .clk(clk_i),
        .valid(valid_i),
        .theta(theta),
        .w(w)
    );

    // -----------------------------------------------------------------
    // Transformations

    clarke_transform #(current::t) clarke_inst (
        .a(i_a),
        .b(i_b),
        .alpha(i_alpha),
        .beta(i_beta)
    );

    cordic_rotation #(current::t) park_inst (
        .alpha(i_alpha),
        .beta(i_beta),
        .angle(theta),
        .q(i_d),
        .d(i_q)
    );

    // -----------------------------------------------------------------
    // Control

    speed_control speed_control_inst (
        .speed_ref(w_ref),
        .speed(w),
        .torque_ref(torq_ref)
    );

    torque_control torque_control_inst (
        .torque_ref(torq_ref),
        .torque(torque)
    );

    field_weakening field_weakening_inst (
        .w(w),
        .i_d(i_d),
        .i_q(i_q),
        .torque(torque)
    );

    current_control current_control_inst (
        .clk_i(clk_i),
        .nrst_i(nrst_i),
        .en_i(en_i),
        .valid(valid_i),
        .i_d(i_d),
        .i_q(i_q),
        .v_dc(v_dc),
        .torq_ref(torq_ref),
        .gains(gains),
        .v_d(v_d),
        .v_q(v_q)
    );

    // -----------------------------------------------------------------
    // Space vector modulation

    cordic_rotation #(voltage::t) inv_park_inst (
        .d(v_d),
        .q(v_q),
        .angle(theta),
        .v_alpha(v_alpha),
        .v_beta(v_beta)
    );

    space_vector space_vector_inst (
        .clk_i(clk),
        .v_alpha(v_alpha),
        .v_beta(v_beta),
        .da_on(da_on),
        .db_on(db_on),
        .dc_on(dc_on)
    );

    // TODO: unir pwm con space vector, o no...

    pwm pwm_inst (
        .clk_i(clk),
        .da_on(da_on),
        .db_on(db_on),
        .dc_on(dc_on),
        .gates(gates)
    );

endmodule