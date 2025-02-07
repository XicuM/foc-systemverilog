`include "../include.svh"

module division #(
    type data_t = logic[9:0],
) (
    input  data_t dividend, divisor,
    output data_t quotient, remainder
);

    `DOUBLE(data_t) temp_remainder;
    data_t quotient_reg;
    data_t partial_remainder;
    data_t divisor_x2, divisor_x1, divisor_xneg1, divisor_xneg2;
    
    always_comb begin
        // Initialize values
        temp_remainder = {{($bits(data_t)){1'd0}}, dividend};
        quotient_reg   = '0;

        // Precompute shifted divisors (for Radix-4 comparison)
        divisor_x2    = divisor << 1;           // 2 * divisor
        divisor_x1    = divisor;                // 1 * divisor
        divisor_xneg1 = ~divisor + 1;           // -1 * divisor
        divisor_xneg2 = ~(divisor << 1) + 1;    // -2 * divisor

        // Iterate over the bits in steps of 2 (Radix-4)
        for (int i=2*$bits(data_t)-2; i>=0; i-=2) begin
            // Extract upper bits
            partial_remainder = temp_remainder[$bits(input_t)-1 -: 2];

            // Compare and select quotient digit (-2, -1, 0, 1, 2)
            if (partial_remainder >= divisor_x2) begin
                quotient_reg[i+:1] = 2;
                temp_remainder = temp_remainder - (divisor_x2 << i);
            end else if (partial_remainder >= divisor_x1) begin
                quotient_reg[i+:1] = 1;
                temp_remainder = temp_remainder - (divisor_x1 << i);
            end else if (partial_remainder < divisor_xneg2) begin
                quotient_reg[i+:1] = -2;
                temp_remainder = temp_remainder - (divisor_xneg2 << i);
            end else if (partial_remainder < divisor_xneg1) begin
                quotient_reg[i+:1] = -1;
                temp_remainder = temp_remainder - (divisor_xneg1 << i);
            end else begin
                quotient_reg[i+:1] = 0;
            end
        end

        // Output results
        quotient  = quotient_reg;
        remainder = temp_remainder;
    end

endmodule

//     logic [2*N-1:0] dividend;  // Extended dividend (for precision)
//     logic [N-1:0] quotient;     // Quotient (final result)
//     logic [N-1:0] remainder;    // Remainder (not used)
//     integer i;

//     always_comb begin
//         // Initialize dividend as a shifted numerator (A << N for fixed-point precision)
//         dividend = {a, {N{1'b0}}};  
//         quotient = 0;
//         remainder = 0;

//         // Long division (N iterations)
//         for (i = N-1; i >= 0; i = i - 1) begin
//             remainder = (remainder << 1) | (dividend[2*N-1]);  // Shift remainder
//             dividend = dividend << 1;  // Shift dividend

//             if (remainder >= b) begin
//                 remainder = remainder - b;
//                 quotient[i] = 1;
//             end
//         end
//     end

//     assign q = quotient;  // Output final quotient (A/B normalized)

// endmodule