// ! # Description 
// ! Motor model

`include "../foc/foc.svh"

module pmsm_model(
    input  logic      clk_i, nrst_i, en_i,
    input  voltage::t v_a, v_b, v_c,
    output current::t i_a, i_b, i_c,
    output angle::t   theta,
    output speed::t   w,
    output torque::t  trq
);
    
    voltage::t v_alpha, v_beta, v_d, v_q;
    current::t i_alpha, i_beta, i_d, i_q;

    // -----------------------------------------------------------------
    // Transformations

    clarke_transform #(voltage_t) clarke_inst (
        .a      (v_a),
        .b      (v_b),
        .alpha  (v_alpha),
        .beta   (v_beta)
    );

    cordic_rotation #(voltage_t) park_inst (
        .alpha  (v_alpha),
        .beta   (v_beta),
        .theta  (theta),
        .d      (v_d),
        .q      (v_q)
    );
    
    // Calculate current
    parameter TS_LD = pmsm::TS / pmsm::INV_LD;
    always_ff @(posedge clk_i) begin: current_calc
        if (!nrst_i) begin
            i_d <= 0;
            i_q <= 0;
        end else if (en_i) begin
            i_d <= (i_d 
                + TS_LD * (v_d 
                    - ((pmsm::RS * i_q) >>> (resistance::F - voltage::F))
                    + ((pmsm::LD * w * i_q) >>> (inductance::F + speed::F + current::F - voltage::F))
                ) >>> (timestep::F + voltage::F - current::F)
            );
            i_q <= (i_q 
                + TS_LD*(v_q 
                    - (pmsm::RS * i_q >>> (resistance::F - voltage::F))
                    + ((pmsm::LQ * w * i_d) >>> (inductance::F + speed::F + current::F - voltage::F))
                ) >>> (timestep::F + voltage::F - current::F)
            );
        end
    end
    
    // Calculate angle
    always_ff @(posedge clk_i) begin: angle_calc
        if (!nrst_i) theta <= 0;
        else if (en_i) begin
            theta <= (theta 
                + (`TS*w) >>> (speed::N + timestep::N - angle::N)
            );
        end
    end

    // Calculate speed
    always_ff @(posedge clk_i) begin: speed_calc
        if (!nrst_i) w <= 0;
        else if (en_i) begin
            w <= (w 
                + `TS/pmsm::J * (trq 
                    - (pmsm::B*w >>> friction::F + speed::F - torque::F)
                ) >>> (timestep::F + torque::F - speed::F)
            );
        end
    end
    
    // -----------------------------------------------------------------
    // Torque equation of PMSM

    inductance::t delta_l;
    assign delta_l = `FIXED(pmsm::LQ - pmsm::LD, inductance::F);

    flux::t flux_pm;
    assign flux_pm = `FIXED(pmsm::FLUX_PM, flux::F);

    `DOUBLE(current::t) id_iq;
    assign id_iq = i_q*i_d >>> (current::F+current::F-2*current::F);

    assign trq = (3/2*pmsm::PP)*(
        (flux_pm * i_q >>> flux::F + current::F - torque::F) -
        (delta_l * id_iq >>> inductance::F + 2*current::F - torque::F)
    );

    // -----------------------------------------------------------------
    // Inverse transformations

    cordic_rotation #(current::t) inv_park_inst (
        .d      (i_d),
        .q      (i_q),
        .theta  (-theta),
        .alpha  (i_alpha),
        .beta   (i_beta)
    );
    
    inv_clarke_transform #(current::t) inv_clarke_inst (
        .alpha  (i_alpha),
        .beta   (i_beta),
        .a      (i_a),
        .b      (i_b),
        .c      (i_c)
    );

endmodule