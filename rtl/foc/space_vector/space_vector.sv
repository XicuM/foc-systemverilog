`include "../foc.svh"
`include "../../macros.svh"
`include "../../math/reciprocal/reciprocal_lut.sv"
`include "sector_selector.sv"

module space_vector (
    input     voltage::t v_alpha, v_beta, v_dc,
    output duty_cycle::t da, db, dc
);

    // Local parameters
    logic [2:0] sector;
    localparam `DOUBLE(voltage::t) SQRT_3 = `FIXED($sqrt(3), voltage::N);
    voltage::t v_dc_inv;
    duty_cycle::t x, y, z, t1, t2, tx, ty, tz;

    sector_selector inst_sector_selector (
        .v_alpha    (v_alpha),
        .v_beta     (v_beta),
        .sector     (sector)
    );

    // Normalize alpha and beta voltages
    reciprocal #(
        .input_t    (voltage::t),
        .output_t   (voltage::t),
        .INPUT_F    (voltage::F),
        .OUTPUT_F   (voltage::I),
        .MAX        (inv::VDC_MAX),
        .MIN        (inv::VDC_MIN)
    ) inst_reciprocal (
        .i          (v_dc),
        .o          (v_dc_inv)
    );

    voltage::t inv_v_phase;
    always_comb begin
        inv_v_phase = SQRT_3*v_dc_inv >>> voltage::N;
        x = inv_v_phase*v_alpha >>> (voltage::N - duty_cycle::F);
        z = inv_v_phase*v_beta  >>> (voltage::N - duty_cycle::F);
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
