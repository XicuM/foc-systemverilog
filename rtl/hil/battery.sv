`include "../macros.svh"
`include "../foc/foc.svh"

module battery #(
    parameter CAPACITY = 1.0,
    parameter N_SERIES = 26,
    parameter N_PARALLEL = 2
)(
    input  logic      clk_i, en_i, nrst_i,  // Clock, enable, reset
    input  current::t i_dc,                 // Current
    output voltage::t v_dc                  // Voltage
);

    soc::t soc, SOC_TABLE [0 : soc::N-1];

    initial begin
        // Read SOC table
        int f = $fopen("soc_table.txt", "r");
        if (f == 0) begin
            $display("Error: Unable to open file 'soc_table.txt'");
            $finish;
        end

        // Assign values to SOC table
        for (int i=0; i<soc::N; i++)
            SOC_TABLE[i] = `FIXED($fscanf(f, "%f\n", SOC_TABLE[i]), voltage::F);
            
        // Close file
        $fclose(f);
    end

    // Battery model
    always_ff @(posedge clk_i)
        if (!nrst_i) soc <= 1;
        else if (en_i) soc <= soc - i_dc*`TS/CAPACITY;
    
    assign v_dc = SOC_TABLE[soc];

endmodule