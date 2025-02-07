`include "../include.svh"

module sine_lut #(
    type data_t = logic signed [15:0],
    type angle_t = logic signed [8:0]
) (
    input  angle_t theta,
    output data_t  sine, cosine
);

    localparam N = $bits(angle_t);
    localparam DEPTH = 1<<(N-2);

    data_t lut [DEPTH-1:0];
    initial for (int i=0; i<DEPTH; i++)
        lut[i] = `FIXED($sin(1.5707963267948966*i/DEPTH), $bits(data_t)-1);

    logic [N-3:0] index;
    assign index = theta[N-3:0];

    always_comb case (theta[N-1:N-2])
        2'b00: begin // 0°–90°
              sine =  lut[ index];
            cosine =  lut[~index];
        end  
        2'b01: begin // 90°–180°
              sine =  lut[~index];
            cosine = -lut[ index];
        end   
        2'b10: begin // 180°–270° 
              sine = -lut[ index];
            cosine = -lut[~index];
        end
        2'b11: begin // 270°–360°
              sine = -lut[~index];
            cosine =  lut[ index];
        end
    endcase
    
endmodule