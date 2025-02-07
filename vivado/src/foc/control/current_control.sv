`include "../../includes.svh"
`include "ctrl_if.sv"

module current_control (
    ctrl_if           ctrl,
    input  logic      clk_i, en_i, nrst_i,
    input  speed::t   w,
    input  flux::t    flx,
    input  current::t i_d_ref, i_q_ref, i_d, i_q,
    input  voltage::t vdc,
    output voltage::t v_d, v_q
);
    voltage::t v_d_coupled, v_q_coupled, v_d_decoupled, v_q_decoupled; 
    voltage::t v_mag, v_mag_sat;

    pi_controller #(
        .INPUT_T    (current::t),
        .INPUT_F    (current::F),
        .OUTPUT_T   (voltage::t),
        .OUTPUT_F   (voltage::F),
        .ANTIWINDUP (1)
    ) d_controller_inst (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .r          (i_d_ref),
        .y          (i_d),
        .kp         (ctrl.dcurr_kp),
        .ki         (ctrl.dcurr_ki),
        .kaw        (ctrl.dcurr_kaw),
        .u          (v_d_coupled),
        .u_sat      (v_d)
    );

    pi_controller #(
        .INPUT_T    (current::t),
        .INPUT_F    (current::F),
        .OUTPUT_T   (voltage::t),
        .OUTPUT_F   (voltage::F),
        .ANTIWINDUP (1)
    ) q_controller_inst (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .r          (i_q_ref),
        .y          (i_q),
        .kp         (ctrl.qcurr_kp),
        .ki         (ctrl.qcurr_ki),
        .kaw        (ctrl.qcurr_kaw),
        .u          (v_q_coupled),
        .u_sat      (v_q)
    );

    // Decoupling
    assign v_d_decoupled = v_q_coupled - (flx * w * i_q) 
        >>> (current::F + speed::F + flux::F - voltage::F);
    assign v_q_decoupled = v_d_coupled + (flx * w * i_d) 
        >>> (current::F + speed::F + flux::F - voltage::F);

    magnitude #(voltage::t) magnitude_inst (
        .clk_i  (clk_i),
        .en_i   (en_i),
        .nrst_i (nrst_i),
        .x      (v_d),
        .y      (v_q),
        .z      (v_mag)
    );

    assign v_mag_sat = `SAT(v_mag, -voltage::MAX, voltage::MAX);
    
    assign v_d = vdc * v_d / v_mag;
    assign v_q = vdc * v_q / v_mag;

endmodule