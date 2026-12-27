module triangle_wave #(
    parameter AMPLITUDE = 66
)(
    input  logic clk_i, en_i, nrst_i,
    output logic [$clog2(AMPLITUDE)-1:0] out
);

    logic up_ndown;

    always_ff @(posedge clk_i)
        if (!nrst_i) up_ndown <= 'b1;
        else if (en_i)
            if (out == AMPLITUDE-2) up_ndown <= 1'b0;
            else if (out == 'b1) up_ndown <= 'b1;

    always_ff @(posedge clk_i)
        if (!nrst_i) out <= 0;
        else if (en_i)
            if (up_ndown) out <= out + 'b1;
            else          out <= out - 'b1;

endmodule