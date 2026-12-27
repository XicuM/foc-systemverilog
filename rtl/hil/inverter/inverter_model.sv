`include "../../foc/foc.svh"

// Ideal inverter module with no switching losses
module inverter_model (
    input  logic [5:0] gates,
    input  voltage::t  v_dc, 
    output voltage::t  v_a, v_b, v_c,
    output current::t  i_a, i_b, i_c
);

    voltage::t v_dc_2;
    assign v_dc_2 = v_dc >>> 1;
    assign v_a = gates[5]? -v_dc_2 : v_dc_2;
    assign v_b = gates[3]? -v_dc_2 : v_dc_2;
    assign v_c = gates[1]? -v_dc_2 : v_dc_2;

endmodule