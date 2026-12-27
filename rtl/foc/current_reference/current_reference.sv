`include "../foc.svh"
`include "../../macros.svh"
`include "mtpa"
`include "../../math/transforms/cordic_rotation"
`include "../ctrl/pi_controller"


module current_reference #(
    parameter logic MTPA_ACTIVE = 0,
    parameter logic FW_ACTIVE = 0
)(
    ctrl_if           ctrl,
    input       logic clk_i, nrst_i, en_i, sel_i,
    input   torque::t trq_ref,
    input  voltage::t v_phase_max, v_m,
    output current::t i_d_ref, i_q_ref
);

    // Torque to current conversion
    // TODO: Only not MPTA_ACTIVE
    localparam current::t
        TORQ_TO_CURR = `FIXED(3/(2*pmsm::PP*pmsm::FLUX_PM), current::F);
    
    angle::t   i_angle_mtpa, i_angle_fw_notlim, i_angle_ref;
    current::t i_s_ref_notlim, i_s_ref;
    
    // Torque to current conversion
    assign i_s_ref_notlim = TORQ_TO_CURR*trq_ref >>> torque::F;
    assign i_s_ref = `MIN(i_s_ref_notlim, `FIXED(inv::I_S_MAX, current::F));

    // MTPA equation
    if (MTPA_ACTIVE) mtpa mtpa_inst(i_s_ref, i_angle_mtpa);

    // Voltage control for Field weakening
    if (FW_ACTIVE) begin
        
        // Voltage magnitude register
        voltage::t v_m_next;
        always_ff @(posedge clk_i)
            if (~nrst_i) v_m_next <= 0;
            else if (en_i) v_m_next <= v_m;

        // Field weakening controller
        pi_controller #(
            .input_t    (voltage::t),
            .output_t   (angle::t),
            .INPUT_F    (voltage::F),
            .OUTPUT_F   (angle::F),
            .P          (0),
            .ANTIWINDUP (1)
        ) fw_controller_inst (
            .clk_i      (clk_i),
            .nrst_i     (nrst_i),
            .en_i       (en_i),
            .sel_i      (sel_i),
            .r          (v_phase_max),
            .y          (v_m_next),
            .kp         (ctrl.fw_kp),
            .ki         (ctrl.fw_ki),
            .kaw        (ctrl.fw_kaw),
            .u          (i_angle_fw_notlim),
            .u_sat      (`SAT(i_angle_fw_notlim, 0, (1<<angle::F)-i_angle_mtpa))
        );
    end


    if (MTPA_ACTIVE || FW_ACTIVE) begin // MTPA or Field Weakening active
        cordic_rotation #(
            .data_t (current::t),
            .angle_t(angle::t)
        ) polar_to_cartesian_inst (
            .x_in   (i_s_ref),
            .y_in   (0),
            .z_in   (i_angle_ref),
            .x_out  (i_d_ref),
            .y_out  (i_q_ref),
            .z_out  ()
        );
    end else begin  // MTPA and Field weakening inactives
        assign i_d_ref = 0;
        assign i_q_ref = i_s_ref;
    end

    // Angle reference assignment
    case ({FW_ACTIVE, MTPA_ACTIVE})
        // Both MTPA and field weakening inactives
        2'b00: begin end
        // MTPA active
        2'b01: assign i_angle_ref = i_angle_mtpa;
        // Field weakening active
        2'b10: begin
            localparam i_angle_mtpa = 0;
            assign i_angle_ref = i_angle_fw;
        end
        // Both MTPA and field weakening actives
        2'b11: assign i_angle_ref = i_angle_mtpa + i_angle_fw;
    endcase

endmodule