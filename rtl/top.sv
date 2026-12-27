`include "macros.svh"
`include "foc/foc.svh"
`include "foc/foc.sv"
`include "math/float/float_to_fixed.sv"
`include "foc/if/ctrl_if.sv"
`include "foc/if/monitor_if.sv"

typedef logic [31:0] int_t; // From 0 to 1, 32 bits

module top (
    input logic clk_i, nrst_i, en_i,
    input float_t w_ref_i, trq_ref_i,
    input int_t v_dc_i, theta_i, i_a_i, i_b_i,
    output logic[5:0] gates_o,
    ctrl_if ctrl,
    monitor_if monitor
);

    voltage::t v_dc;
    torque::t trq_ref;
    speed::t w_ref;
    angle::t theta;
    current::t i_a, i_b;
    duty_cycle::t da, db, dc, da_reg, db_reg, dc_reg;

    // Convert float to fixed point
    float_to_fixed #(torque::t) inst_float2fix_trq_ref (trq_ref_i, trq_ref);
    float_to_fixed #(speed::t)  inst_float2fix_w_ref   (w_ref_i, w_ref);

    // Define counter
    logic [$clog2(timing::CYCLES_TS)-1:0] cnt;
    `cnt_reg(cnt, en_i, '0, timing::CYCLES_TS)

    // -----------------------------------------------------------------
    // Field Oriented Control Unit

    // Register inputs
    always_ff @(posedge clk_i)
        if (nrst_i) begin
            trq_ref_reg <= '0;
            w_ref_reg <= '0;
        end
        else if (cnt == '0) begin
            trq_ref_reg <= trq_ref;
            w_ref_reg <= w_ref;
        end

    foc inst_foc (
        .clk_i      (clk_i),
        .nrst_i     (nrst_i),
        .start_i    (start_i),
        .v_dc_i     (v_dc_reg),
        .trq_ref_i  (trq_ref_reg),
        .w_ref_i    (w_ref_reg),
        .theta_i    (theta_reg),
        .i_a_i      (i_a_reg),
        .i_b_i      (i_b_reg),
        .da_o       (da),
        .db_o       (db),
        .dc_o       (dc),
        .ctrl       (ctrl),
        .monitor    (monitor)
    );

    // Register outputs
    always_ff @(posedge clk_i)
        if (nrst_i) begin
            da_reg <= 0;  db_reg <= 0;  dc_reg <= 0;
        end else if (cnt == timing::CYCLES_FOC_CALC) begin
            da_reg <= da; db_reg <= db; dc_reg <= dc;
        end

    // -----------------------------------------------------------------
    // PWM

    triangle_wave #(timing::CYCLES_TS) inst_triangle_wave (
        .clk_i  (clk_i),
        .nrst_i (nrst_i),
        .en_i   (en_i),
        .out    (wave)
    );

    // assign gates_o = {
    //     (wave + CYCLES_DEADTIME/2 <= da_reg), (wave - CYCLES_DEADTIME/2 > da_reg),
    //     (wave + CYCLES_DEADTIME/2 <= db_reg), (wave - CYCLES_DEADTIME/2 > db_reg), 
    //     (wave + CYCLES_DEADTIME/2 <= dc_reg), (wave - CYCLES_DEADTIME/2 > dc_reg)
    // };
    assign gates_o = {
        (wave <= da_reg), (wave > da_reg),
        (wave <= db_reg), (wave > db_reg), 
        (wave <= dc_reg), (wave > dc_reg)
    };

endmodule