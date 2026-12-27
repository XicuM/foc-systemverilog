`include "../../macros.svh"

module sqrt #(
    type output_t = logic signed [15:0],
    parameter OUTPUT_F = 10,
    parameter OUTPUT_I = $bits(output_t)-OUTPUT_F-1,
    type input_t = logic signed [$bits(output_t)+OUTPUT_I:0],
    parameter INPUT_F = OUTPUT_F
)(
    input input_t i,
    output output_t o
);

    localparam DEPTH = 1<<($bits(input_t)-1);
    (* ram_style = "block" *) output_t LUT [DEPTH-1:0];
    initial for (int j=0; j<DEPTH; j++)
        LUT[j] = `FIXED($sqrt(real'(j)/(1<<(INPUT_F))), OUTPUT_F);
    assign o = LUT[i];

endmodule