`include "../../include.svh"
`include "../../math/division.sv"

module space_vector (
    input     voltage::t v_alpha, v_beta, v_dc,
    output duty_cycle::t da, db, dc
);

    // Local parameters
    logic [2:0] sector;
    localparam `DOUBLE(duty_cycle::t) SQRT_3 = `FIXED($sqrt(3), duty_cycle::F);
    duty_cycle::t v_alpha_norm, v_beta_norm;
    duty_cycle::t x, y, z, t1, t2, tx, ty, tz;

    // Sector selector
    sector_selector sector_selector_inst (
        .v_alpha(v_alpha),
        .v_beta(v_beta),
        .sector(sector)
    );
    
    division #(voltage::t) normalize_v_alpha_inst (
        .dividend(v_alpha), .divisor(v_dc),
        .quotient(v_alpha_norm), .remainder()
    );

    division #(voltage::t) normalize_v_beta_inst (
        .dividend(v_beta), .divisor(v_dc),
        .quotient(v_beta_norm), .remainder()
    );

    always_comb begin

        x = SQRT_3*v_alpha_norm >>> duty_cycle::F;
        z = SQRT_3*v_beta_norm >>> duty_cycle::F;
        y = z >>> 1;

        // Calculation of high time
        case (sector)
            3'b001:  begin t1 =  z; t2 =  x; end
            3'b010:  begin t1 =  y; t2 = -z; end
            3'b011:  begin t1 =  x; t2 = -y; end
            3'b100:  begin t1 = -z; t2 = -x; end
            3'b101:  begin t1 = -y; t2 = -x; end
            3'b110:  begin t1 =  z; t2 =  y; end
            default: begin t1 =  0; t2 =  0; end
        endcase

        // Calculation of duty cycles
        tx = (1 - t1 - t2) >> 2;
        ty = (1 - t1 + t2) >> 2;
        tz = (1 + t1 + t2) >> 2;

        // Assign duty cycles to phase outputs
        case (sector)
            3'b001:  begin da = tx; db = ty; dc = tz; end
            3'b010:  begin da = ty; db = tx; dc = tz; end
            3'b011:  begin da = tz; db = tx; dc = ty; end
            3'b100:  begin da = tz; db = ty; dc = tx; end
            3'b101:  begin da = ty; db = tx; dc = tx; end
            3'b110:  begin da = tx; db = tx; dc = ty; end
            default: begin da =  0; db =  0; dc =  0; end
        endcase
        
    end

endmodule