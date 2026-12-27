`include "../../macros.svh"

// TODO: move pi_controller to math library and add derivative term
module pi_controller #(
    type input_t = logic signed [10:0],
    type output_t = logic signed [8:0],
    parameter logic P = 1,
    parameter logic I = 1,
    parameter INPUT_F = 8,
    parameter OUTPUT_F = 4,
    parameter ANTIWINDUP = 0
)(
    input     logic clk_i, en_i, nrst_i, sel_i, // Clock, enable, reset, selector
    input   input_t r, y,                       // Reference, feedback 
    input   input_t kp, ki, kaw,                // Gains
    input  output_t u_sat,                      // Saturated output
    output output_t u                           // Output
);

    // Error, accumulator and accumulator input
    typedef logic signed [$bits(input_t)+$bits(output_t)-1:0] reg_t;
    reg_t e, acc, acc_input;

    // Error calculation
    assign e = r - y;

    // Accumulator
    // if (I) always_ff @(posedge clk_i)
    //     if (!nrst_i) acc <= 0;
    //     else if (en_i) acc <= acc + acc_input;
    if (I) begin `sel4_reg(reg_t, acc_input, acc); end

    // Generate accumulator logic depending on anti-windup implementation
    if (ANTIWINDUP) assign acc_input = e + (kaw * (u_sat-u) >>> OUTPUT_F); 
                    // porque type(kaw) = type(e)
    else            assign acc_input = e;

    // Output assignment
    case ({I, P})
        2'b00: assign u = 0;
        2'b01: assign u = (kp*e >>> 2*INPUT_F - OUTPUT_F);
        2'b10: assign u = (ki*acc >>> 2*INPUT_F - OUTPUT_F);
        2'b11: assign u = ((kp*e + ki*acc) >>> 2*INPUT_F - OUTPUT_F);
    endcase
endmodule