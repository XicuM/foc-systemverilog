`include "../../include.svh"

module pwm #(
    parameter N = 1000
)(
    input                clk_i, nrst_i, en_i,
    input  duty_cycle::t da_i, db_i, dc_i,
    output logic [5:0]   gates_o
);
    
    duty_cycle::t wave, da, db, dc;
    logic pwm1, pwm2, pwm3;
    
    triangle_wave #(N) triangle_wave_inst (
        .clk_i(clk_i),
        .nrst_i(nrst_i),
        .en_i(en_i),
        .out(wave)
    );

    always_ff @(posedge clk_i)
        if      (~nrst_i) begin da <=    0; db <=    0; dc <=    0; end
        else if (en_i)    begin da <= da_i; db <= db_i; dc <= dc_i; end

    assign pwm1 = wave > da;
    assign pwm2 = wave > db;
    assign pwm3 = wave > dc;
    assign gates_o = {~pwm1, pwm1, ~pwm2, pwm2, ~pwm3, pwm3};

endmodule