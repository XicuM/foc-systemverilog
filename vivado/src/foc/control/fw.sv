`include "../../include.svh"
`include "ctrl_if.sv"

module fw (
    ctrl_if ctrl,
    input  clk_i, nrst_i, en_i,
    input  voltage::t v_dc, v_mag,
    output current::t id_ref
);

    current::t id_ref_no_sat;

    pi_controller #(
        .input_t    (voltage::t),
        .output_t   (current::t),
        .INPUT_F    (voltage::F),
        .OUTPUT_F   (current::F),
        .ANTIWINDUP (1)
    ) field_weakening_controller_inst (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .en_i       (en_i),
        .r          (v_dc),
        .y          (v_mag),
        .kp         (ctrl.fw_kp),
        .ki         (ctrl.fw_ki),
        .kaw        (ctrl.fw_kaw),
        .u          (id_ref_no_sat),
        .u_sat      (id_ref)
    );

    // TODO: implicit conversion from real to int
    assign id_ref = `SAT(id_ref_no_sat, -current::MAX, current::MAX);

endmodule