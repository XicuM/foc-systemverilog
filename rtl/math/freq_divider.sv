module freq_divider #(
    parameter int N = 6250   // Divide from 100 MHz to 16 kHz
)(
    input  logic clk_i, en_i, nrst_i,
    output logic clk_o
);

    logic [$clog2(N):0] count;

    assign clk_o = ~|count;

    always_ff @(posedge clk_i)
        if (!nrst_i) count <= 0;
        else if (en_i)
            if (clk_o) count <= N - 1;
            else count <= count - 'b1;

endmodule