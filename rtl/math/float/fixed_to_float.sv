`include "float.svh"

module fixed_to_float #(
    parameter N_BITS = 16,
    parameter F_BITS = 4,
    type fixed_t = logic signed [N_BITS-1:0]
)(
    input  fixed_t fixed_i,
    output float_t float_o
);

    logic [23:0] abs_value;
    logic [4:0] point_index;
    
    always_comb begin 

        // Convert to absolute value
        abs_value = fixed_i<0 ? -fixed_i : fixed_i;

        // Priority encoder to find the most significant bit of mantissa
        point_index = '0;
        for (int i = 23; i >= 0; i--)
            if (abs_value[i]) begin
                point_index = i;
                break; 
            end

        // Convert to IEEE 754 format
        fp.members.sign = fixed_i<0;
        fp.members.exponent = point_index + ('d127 - F_BITS);
        fp.members.mantissa = abs_value[22:0] << ('d23 - point_index);
        float_o = fp.value;

    end

endmodule