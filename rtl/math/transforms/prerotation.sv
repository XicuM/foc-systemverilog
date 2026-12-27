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
        2'b00: begin // I Quadrant (0º - 90º)
            x_out =  x_in;
            y_out =  y_in;
        end
        2'b01: begin // II Quadrant (90º - 180º)
            x_out =  y_in;
            y_out = -x_in;
        end
        2'b11: begin // III Quadrant (180º - 270º)
            x_out = -x_in;
            y_out = -y_in;
        end 
        2'b10: begin // IV Quadrant (270º - 360º)
            x_out = -y_in;
            y_out = x_in;
        end
    endcase

    assign z_out = -z_in[$bits(angle_t)-3:0];

endmodule