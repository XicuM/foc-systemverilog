`include "../../macros.svh"

module reciprocal #(
    parameter WIDTH = 16,    // Bit width of input and output
    parameter ITERATIONS = 4 // Number of iterations for approximation
)(
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  start,
    input  logic [WIDTH-1:0]       a, // Dividend
    input  logic [WIDTH-1:0]       b, // Divisor
    output logic [WIDTH-1:0]       quotient, // Result of a / b
    output logic                  done
);

    logic [WIDTH-1:0] x, x_next;      // Approximation for 1/b
    logic [WIDTH-1:0] a_reg;          // Register for dividend a
    logic [WIDTH-1:0] b_reg;          // Register for divisor b
    logic [WIDTH-1:0] product;        // Product of a and 1/b
    logic [3:0] iteration_count;      // Iteration counter

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x <= 0;
            iteration_count <= 0;
            done <= 0;
        end else if (start) begin
            a_reg <= a;
            b_reg <= b;
            x <= {WIDTH{1'b1}}; // Initial guess for 1/b: x_0 = 1
            iteration_count <= 0;
            done <= 0;
        end else if (iteration_count < ITERATIONS) begin
            // Apply Newton-Raphson update rule: x_next = x * (2 - b * x)
            x_next <= x * (2 - (b_reg * x >> (WIDTH/2)));
            x <= x_next;
            iteration_count <= iteration_count + 1;
        end else begin
            // After iteration, compute quotient
            product <= a_reg * x;
            quotient <= product >> (WIDTH/2);  // Adjust the result by shifting
            done <= 1;  // Signal that the division is done
        end
    end

endmodule
