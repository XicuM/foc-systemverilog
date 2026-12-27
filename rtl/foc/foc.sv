`include "foc.svh"
`include "../math/transforms/cordic_rotation"

module foc (
    input          logic clk_i, nrst_i, start_i,
    input     voltage::t v_dc_i,
    input      torque::t trq_ref_i,
    input       speed::t w_ref_i,
    input       angle::t theta_i,
    input     current::t i_a_i, i_b_i,
    output duty_cycle::t da_o, db_o, dc_o,
    ctrl_if              ctrl,
    monitor_if.writer    monitor
);

    voltage::t v_alpha, v_beta, v_d, v_q, v_phase_max, v_m;
    speed::t   w;
    torque::t  trq_ref;

    localparam voltage::t INV_SQRT3 = `FIXED(1/$sqrt(3), voltage::F);

    // -----------------------------------------------------------------
    // Speed estimator
        
    speed_estimator speed_estimator_inst (
        .clk    (clk_i),
        .valid  (valid_i),
        .theta  (theta_i),
        .w      (w)
    );

    // -----------------------------------------------------------------
    // Speed controller

    // Speed controller active
    if (SPEED_CTRL_ACTIVE) begin

        torque::t speed_ctrl_output, speed_ctrl_out_sat;

        pi_controller #(
            .INPUT_T    (speed::t),
            .INPUT_F    (speed::F),
            .OUTPUT_T   (torque::t),
            .OUTPUT_F   (torque::F),
            .ANTIWINDUP (1)
        ) speed_ctrl_inst (
            .clk_i      (clk_i), 
            .nrst_i     (nrst_i), 
            .en_i       (en_i),
            .r          (`SAT(w_ref_i, -pmsm::SPEED_MAX, pmsm::SPEED_MAX)),
            .y          (w),
            .kp         (ctrl.speed_kp),
            .ki         (ctrl.speed_ki),
            .kaw        (ctrl.speed_kaw),
            .u          (speed_ctrl_out),
            .u_sat      (speed_ctrl_out_sat)
        );

        assign speed_ctrl_out_sat = `MIN(speed_ctrl_out, torque::MAX);
        assign trq_ref = `SAT(trq_ref_i, -speed_ctrl_out_sat, speed_ctrl_out_sat);
    end 

    // -----------------------------------------------------------------
    // Current reference generation

    current_reference #(
        .MTPA_ACTIVE(0),
        .FW_ACTIVE  (0)
    ) current_reference_inst (
        .trq_ref        (`SAT(trq_ref_i, -torque::MAX, torque::MAX)),
        .v_phase_max    (INV_SQRT3 * v_dc_i >>> voltage::F),
        .v_m            (v_m),
        .i_d_ref        (i_d_ref),
        .i_q_ref        (i_q_ref)
    );

    // -----------------------------------------------------------------
    // Current transformations

    current::t i_alpha, i_beta, i_d, i_q;

    clarke_transform #(
        .data_t (current::t)
    ) clarke_inst (
        .a      (i_a),
        .b      (i_b),
        .alpha  (i_alpha),
        .beta   (i_beta)
    );

    cordic_rotation #(
        .data_t (current::t),
        .angle_t(angle::t)
    ) park_inst (
        .x_in   (i_alpha),
        .y_in   (i_beta),
        .z_in   (theta),
        .x_out  (i_d),
        .y_out  (i_q)
    );

    // -----------------------------------------------------------------
    // Current controllers

    current_control current_control_inst (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .gains      (gains),
        .v_phase_max(v_dc),
        .w          (w),
        .i_d_ref    (i_d_ref),
        .i_q_ref    (i_q_ref),
        .v_d        (v_d),
        .v_q        (v_q),
        .v_m        (v_m_next)
    );

    // -----------------------------------------------------------------
    // Space Vector PWM

    cordic_rotation #(
        .data_t (voltage::t),
        .angle_t(angle::t)
    ) inv_park_inst (
        .x_in   (v_d),
        .y_in   (v_q),
        .z_in   (-theta),
        .x_out  (v_alpha),
        .y_out  (v_beta)
    );

    space_vector space_vector_inst (
        .clk_i  (clk),
        .nrst_i (nrst_i),
        .en_i   (en_i),
        .v_alpha(v_alpha),
        .v_beta (v_beta),
        .da_on  (da_on),
        .db_on  (db_on),
        .dc_on  (dc_on)
    );

    // -----------------------------------------------------------------
    // Monitor interface

    assign monitor.v_dc = v_dc_i;
    assign monitor.speed = w;
    assign monitor.dcurr_ref = i_d_ref;
    assign monitor.qcurr_ref = i_q_ref;
    assign monitor.dcurr_meas = i_d;
    assign monitor.qcurr_meas = i_q;
    assign monitor.speed_meas = w;

endmodule