module pi_controller #(
    type input_t = logic signed [9:0],
    type output_t = logic signed [8:0],
    parameter INPUT_F = 8,
    parameter OUTPUT_F = 4,
    parameter ANTIWINDUP = 0
)(
    input  logic    clk_i, en_i, nrst_i,    // Clock, enable, reset
    input  input_t  r, y,                   // Reference, feedback
    input  input_t  kp, ki, kaw,            // Gains
    input  output_t u_sat,                  // Saturated output
    output output_t u                       // Output
);

    // Error, accumulator and accumulator input
    logic signed [$bits(input_t)+$bits(output_t)-1:0] e, acc, acc_input;  

    // Error calculation
    assign e = r - y;

    // Accumulator
    always_ff @(posedge clk_i)
        if (!nrst_i) acc <= 0;
        else if (en_i) acc <= acc + acc_input;

    // Generate accumulator logic depending on anti-windup implementation
    generate
        if (ANTIWINDUP) assign acc_input = e + (kaw*(u_sat - u) >>> OUTPUT_F); 
                        // porque type(kaw) = type(e)
        else            assign acc_input = e;
    endgenerate

    // Output assignment
    assign u = (kp*e + ki*acc) >>> (2*INPUT_F - OUTPUT_F);

endmodule