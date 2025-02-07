`include "../../includes.svh"
`include "ctrl_if.sv"

module speed_controller (
    ctrl_if ctrl,
    input  clk_i, nrst_i, en_i,
    input  speed::t  w_ref, w,
    input  torque::t trq_ref,
    output torque::t trq
);
    
    torque::t trq_not_sat, trq_sat;

    pi_controller #(
        .INPUT_T(speed::t),
        .INPUT_F(speed::F),
        .OUTPUT_T(torque::t),
        .OUTPUT_F(torque::F),
        .ANTIWINDUP(1)
    ) speed_controller_inst (
        .clk_i(clk_i), 
        .nrst_i(nrst_i), 
        .en_i(en_i),
        .r(w_ref), 
        .y(w),
        .kp(ctrl.speed_kp),
        .ki(ctrl.speed_ki),
        .kaw(ctrl.speed_kaw),
        .u(trq_not_sat),
        .u_sat(trq_ref)
    );

    assign trq_sat = `SAT(trq_not_sat, -torque::MAX, torque::MAX);
    assign trq = `SAT(trq_ref, -trq_sat, trq_sat);

endmodule