`include "../../macros.svh"
`include "../foc.svh"

module sector_selector (
    input  voltage::t  v_alpha, v_beta,
    output logic [2:0] sector
);

    localparam `DOUBLE(voltage::t) SQRT_3 = `FIXED($sqrt(3), voltage::N);
    voltage::t temp;

    assign temp = (SQRT_3*v_alpha) >>> voltage::N;
    assign sector[2] = (temp - v_beta) > 0;
    assign sector[1] = (temp + v_beta) > 0;
    assign sector[0] = v_beta < 0;
    
endmodule