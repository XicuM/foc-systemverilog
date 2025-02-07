`include "float.svh"

module fixed2float #(
    type fixed_t = logic signed [15:0],
    parameter FRACTIONAL_BITS = 8
)(
    input  fixed_t in,
    output logic [31:0] out
);

    logic [23:0] abs_value;
    logic [4:0] point_index;
    
    always_comb begin 

        // Convert to absolute value
        abs_value = in<0 ? -in : in;

        // Priority encoder to find the most significant bit of mantissa
        if      (abs_value[23]) point_index = 'd23;
        else if (abs_value[22]) point_index = 'd22;
        else if (abs_value[21]) point_index = 'd21;
        else if (abs_value[20]) point_index = 'd20;
        else if (abs_value[19]) point_index = 'd19;
        else if (abs_value[18]) point_index = 'd18;
        else if (abs_value[17]) point_index = 'd17;
        else if (abs_value[16]) point_index = 'd16;
        else if (abs_value[15]) point_index = 'd15;
        else if (abs_value[14]) point_index = 'd14;
        else if (abs_value[13]) point_index = 'd13;
        else if (abs_value[12]) point_index = 'd12;
        else if (abs_value[11]) point_index = 'd11;
        else if (abs_value[10]) point_index = 'd10;
        else if (abs_value[9])  point_index = 'd09;
        else if (abs_value[8])  point_index = 'd08;
        else if (abs_value[7])  point_index = 'd07;
        else if (abs_value[6])  point_index = 'd06;
        else if (abs_value[5])  point_index = 'd05;
        else if (abs_value[4])  point_index = 'd04;
        else if (abs_value[3])  point_index = 'd03;
        else if (abs_value[2])  point_index = 'd02;
        else if (abs_value[1])  point_index = 'd01;
        else                    point_index = 'd00;

        // Convert to IEEE 754 format
        fp.fields.sign = in<0;
        fp.fields.exponent = point_index + (127-FRACTIONAL_BITS);
        fp.fields.mantissa = abs_value[22:0]; // Remove the implicit 1
        out = fp.value;

    end

endmodule