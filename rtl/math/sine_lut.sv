`include "../macros.svh"

module sine_lut #(
    parameter type data_t  = logic signed [15:0],
    parameter type angle_t = logic signed [8:0]
) (
    input  angle_t theta,
    output data_t  sine, cosine
);

    localparam N = $bits(angle_t);
    localparam DEPTH = 1 << (N-2);

    logic [N-3:0] index;
    logic [1:0] quadrant;
    assign index = theta[N-3:0];
    assign quadrant = theta[N-1:N-2];

    (* ram_style = "block" *) data_t SINE_LUT [DEPTH-1:0];
    initial for (int i=0; i<DEPTH; i++)
        SINE_LUT[i] = `FIXED($sin(`PI/2*i/DEPTH), $bits(data_t)-1);

    always_comb case (quadrant)
        2'b00: begin // I Quadrant (0° - 90°)
              sine =  SINE_LUT[ index];
            cosine =  SINE_LUT[~index];
        end  
        2'b01: begin // II Quadrant (90° - 180°)
              sine =  SINE_LUT[~index];
            cosine = -SINE_LUT[ index];
        end   
        2'b10: begin // III Quadrant (180° - 270°)
              sine = -SINE_LUT[ index];
            cosine = -SINE_LUT[~index];
        end
        2'b11: begin // IV Quadrant (270° - 360°)
              sine = -SINE_LUT[~index];
            cosine =  SINE_LUT[ index];
        end
    endcase
    
endmodule