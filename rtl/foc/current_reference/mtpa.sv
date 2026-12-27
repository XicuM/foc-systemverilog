`include "../foc.svh"
`include "../../macros.svh"

module mtpa (
    input current::t i_s,
    output  angle::t i_angle_ref
);

    localparam DEPTH = current::DEPTH>>1; // Only positive values

    (* ram_style = "block" *) angle::t MTPA_LUT [0:DEPTH-1];
    initial begin
        real i, x;
        for (int j=0; j<DEPTH; j++) begin
            i = `REAL(j, current::F);
            x = pmsm::FLUX_PM/(4.0e-3*(pmsm::LQ-pmsm::LD)*i);
            MTPA_LUT[j] = `FIXED($asin(x-$sqrt(x*x+0.5))/2.0/`PI, angle::F);
        end
    end

    assign i_angle_ref = MTPA_LUT[i_s[current::N-2:0]];

endmodule