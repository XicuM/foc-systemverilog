`include "pi_controller.sv"
`include "../foc.svh"
`include "../if/ctrl_if.sv"
`include "../../math/magnitude.sv"
`include "../../math/reciprocal/reciprocal_lut.sv"

module current_ctrl (
    input       logic  clk_i, en_i, nrst_i, sel_i,
    input    speed::t  w,
    input  current::t  i_d_ref, i_q_ref, i_d, i_q,
    input  voltage::t  v_phase_max,
    output voltage::t  v_d, v_q,
    output voltage::t  v_m, v_m_inv,
    ctrl_if.reader     ctrl
);

    localparam flux::t flx = `FIXED(pmsm::FLUX, flux::F);
    voltage::t v_d_uncompensated, v_q_uncompensated;
    voltage::t v_d_compensated,   v_q_compensated; 
    
    // -----------------------------------------------------------------
    // PI Controllers

    pi_controller #(
        .input_t    (current::t),
        .INPUT_F    (current::F),
        .output_t   (voltage::t),
        .OUTPUT_F   (voltage::F),
        .ANTIWINDUP (0)
    ) inst_dcontroller (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .sel_i      (sel_i),
        .r          (i_d_ref),
        .y          (i_d),
        .kp         (ctrl.dcurr_kp),
        .ki         (ctrl.dcurr_ki),
        .kaw        (ctrl.dcurr_kaw),
        .u          (v_d_uncompensated),
        .u_sat      (v_d)
    );

    pi_controller #(
        .input_t    (current::t),
        .INPUT_F    (current::F),
        .output_t   (voltage::t),
        .OUTPUT_F   (voltage::F),
        .ANTIWINDUP (0)
    ) inst_qcontroller (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .sel_i      (sel_i),
        .r          (i_q_ref),
        .y          (i_q),
        .kp         (ctrl.qcurr_kp),
        .ki         (ctrl.qcurr_ki),
        .kaw        (ctrl.qcurr_kaw),
        .u          (v_q_uncompensated),
        .u_sat      (v_q)
    );

    // Feedforward compensation
    assign v_d_compensated = v_q_uncompensated - (
        (flx * w * i_q) >>> (flux::F + speed::F + current::F - voltage::F));
    assign v_q_compensated = v_d_uncompensated + (
        (flx * w * i_d) >>> (flux::F + speed::F + current::F - voltage::F));

    magnitude #(
        .input_t(voltage::t)
    ) inst_magnitude (
        .x      (v_d),
        .y      (v_q),
        .z      (v_m)
    );

    reciprocal #(
        .input_t(voltage::t), 
        .output_t(voltage::t), 
        .INPUT_F(voltage::F), 
        .INPUT_F(voltage::F), 
        .MAX(inv::VDC_MAX),
        .MIN(inv::VDC_MIN)
    ) inst_reciprocal (
        .x (v_m),
        .y (v_m_inv)
    );

    // -----------------------------------------------------------------
    // Voltage limitation

    voltage::t lim_ratio;
    assign lim_ratio = v_phase_max * v_m_inv;

    assign v_d = (v_m > v_phase_max) ? 
        (v_d_compensated * lim_ratio >>> voltage::N) : v_d_compensated;

    assign v_q = (v_m > v_phase_max) ?
        (v_q_compensated * lim_ratio >>> voltage::N) : v_q_compensated;

endmodule


module current_ctrl_tb;

    ctrl_if ctrl();
    monitor_if monitor();
    logic clk_i, en_i, nrst_i, sel_i;
    speed::t w;
    current::t i_d_ref, i_q_ref, i_d, i_q;
    voltage::t v_phase_max, v_d, v_q, v_m, v_m_inv;

    current_ctrl inst_current_ctrl(
        .clk_i          (clk_i),
        .en_i           (en_i),
        .nrst_i         (nrst_i),
        .ctrl           (ctrl.reader),
        .w              (w),
        .i_d_ref        (i_d_ref),
        .i_q_ref        (i_q_ref),
        .i_d            (i_d),
        .i_q            (i_q),
        .v_phase_max    (v_phase_max),
        .v_d            (v_d),
        .v_q            (v_q),
        .v_m            (v_m),
        .v_m_inv        (v_m_inv)
    );

endmodule
