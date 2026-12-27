// Hardware in the Loop (HIL) module
// This module is used to simulate the inverter and the motor

`include "../macros.svh"
`include "../foc/foc.svh"
`include "../foc/foc.sv"

module hil (
    input     logic clk_i, nrst_i, en_i,
    input  speed::t w_ref,
    input torque::t torq_ref
);

    current::t i_dc, i_a, i_b, i_c;
    voltage::t v_dc, v_a, v_b, v_c;
    angle::t   theta;

    localparam voltage::t V_DC_MAX = `FIXED(600, voltage::F);

    foc foc_inst (
        .clk_i(clk_i), .en_i(en_i), .nrst_i(nrst_i),
        .w_ref(w_ref), .torq_ref(torq_ref),
        .theta(theta), .i_a(i_a), .i_b(i_b),
        .gates(gates)
    );

    battery #(
        .CAPACITY(1.0),
        .N_SERIES(26),
        .N_PARALLEL(2)
    ) battery_inst (
        .clk_i(clk_i), .en_i(en_i), .nrst_i(nrst_i),
        .v_dc(v_dc), .i_dc(i_dc)
    );

    inverter inverter_inst (
        .gates(gates),
        .v_dc(v_dc), .i_dc(i_dc),
        .v_a(v_a), .v_b(v_b), .v_c(v_c)
    );

    motor motor_inst (
        // Syncronous inputs
        .clk_i(clk_i), .en_i(en_i), .nrst_i(nrst_i),
        // Input voltage
        .v_a(v_a), .v_b(v_b), .v_c(v_c),
        // Output current
        .i_a(i_a), .i_b(i_b), .i_c(i_c),
        // Output angle, speed and torque
        .theta(theta), .w(), .trq()
    );
    
endmodule