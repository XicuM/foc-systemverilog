module prerotation #(
    type data_t = logic signed [15:0],
    type angle_t = logic signed [8:0]
)(
    input   data_t x_in,  y_in,
    input  angle_t z_in,
    output  data_t x_out, y_out,
    output angle_t z_out
);

    always_comb case ({ y_in[$bits(data_t)-1], x_in[$bits(data_t)-1] })
        2'b00: begin // I Quadrant
            x_out =  x_in;
            y_out =  y_in;
        end
        2'b01: begin // II Quadrant
            x_out =  y_in;
            y_out = -x_in;
        end
        2'b11: begin // III Quadrant
            x_out = -x_in;
            y_out = -y_in;
        end
        2'b10: begin // IV Quadrant
            x_out = -y_in;
            y_out = x_in;
        end
    endcase

    assign z_out = -z_in[$bits(angle_t)-3:0];

endmodule