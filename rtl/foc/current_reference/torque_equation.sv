`include "../foc.svh"
`include "../../macros.svh"
`include "../../math/sqrt/sqrt_lut.sv"

module torque_equation (
    input  torque::t  trq, 
    input  angle::t   gamma,
    output current::t i_s
);

    localparam DEPTH = angle::DEPTH>>2; // Only II Quadrant

    // First term
    `DOUBLE(current::t) LUT_1 [DEPTH-1:0];
    initial begin
        real angl, value;
        for (int i=0; i<DEPTH; i++) begin
            angl = 2*`PI*`REAL(i, angle::F);
            value = pmsm::FLUX_PM / (2e-3 * (pmsm::LQ-pmsm::LD) * $cos(angl));
            LUT_1[i] = `FIXED(value, current::F);
        end
    end

    // Second term
    `DOUBLE(current::t) LUT_2 [DEPTH-1:0];
    initial begin
        real angl, value;
        for (int i=0; i<DEPTH; i++) begin
            angl = 4*`PI*`REAL(i, angle::F);
            value = 4 / (3e-3 * pmsm::PP * (pmsm::LQ-pmsm::LD) * $sin(2*angl));
            LUT_2[i] = `FIXED(value, current::F);
        end
    end

    `DOUBLE(current::t) x;
    current::t sqrt_o;
    assign x = LUT_1[gamma]*LUT_1[gamma] >>> current::F;
    sqrt #(
        .input_t    (`DOUBLE(current::t)),
        .INPUT_F    (2*current::F),
        .output_t   (current::t),
        .OUTPUT_F   (current::F)
    ) sqrt_inst (
        .i          ((x*x >>> current::F) + (LUT_2[gamma]*trq >>> torque::F)), 
        .o          (sqrt_o)
    );
    assign i_s = - sqrt_o + x;

endmodule