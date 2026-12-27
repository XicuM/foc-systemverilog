`include "../../macros.svh"

module reciprocal #(
    type input_t = logic signed [7:0],
    type output_t = logic signed [7:0],
    parameter INPUT_F = 2,
    parameter OUTPUT_F = 6,
    parameter MAX = 50,
    parameter MIN = 1
)(
    input  input_t  i,
    output output_t o
);
    
    localparam MAX_FIXED = `FIXED(MAX, INPUT_F);
    localparam MIN_FIXED = `FIXED(MIN, INPUT_F);
    localparam DEPTH = MAX_FIXED - MIN_FIXED + 1;
    
    (* ram_style = "block" *) output_t LUT[0:DEPTH-1];
    initial for (int j=MIN_FIXED; j<MAX_FIXED+1; j++)
        LUT[j-MIN_FIXED] = `FIXED(real'(1<<INPUT_F)/j, OUTPUT_F);

    assign o = (i >= MIN_FIXED && i <= MAX_FIXED) ? LUT[i-MIN_FIXED] : '0;

endmodule