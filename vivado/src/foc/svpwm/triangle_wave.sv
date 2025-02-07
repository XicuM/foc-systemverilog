module triangle_wave #(
    parameter AMPLITUDE = 66
)(
    input  logic clk_i, en_i, nrst_i,
    output logic [$clog2(AMPLITUDE)-1:0] out
);

    logic up_ndown;
    logic [$clog2(AMPLITUDE)-1:0] count;

    always_ff @(posedge clk_i)
        if (!nrst_i) up_ndown <= 1'b1;
        else if (en_i)
            if (count == AMPLITUDE-2) up_ndown <= 1'b0;
            else if (count == 1) up_ndown <= 1'b1;

    always_ff @(posedge clk_i)
        if (!nrst_i) count <= 0;
        else if (en_i)
            if (up_ndown) count <= count + 1'b1;
            else count <= count - 1'b1;

    assign out = count;

endmodule