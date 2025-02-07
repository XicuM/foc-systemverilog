`include "../../include.svh"

module mtpa (
    input  torque::t  torque_ref,
    input  speed::t   speed,
    output current::t i_d_ref, i_q_ref
);
    // https://es.mathworks.com/help/mcb/ref/mtpacontrolreference.html

    // Generate LUT
    DATA_T MTPA_TABLE [0:DEPTH-1];
    initial for (int i=0; i<DEPTH; i++)
        MTPA_TABLE[i] = $atan(2**(-i))*(1<<$bits(DATA_T));

    // Intermediate steps
    assign i_d_squared = i_d*i_d >>> current::F;
    assign i_q_squared = i_q*i_q >>> current::F;

    // Output
    assign i_d_ref = (speed > speed_base) ? max(i_d_fw, -i_max) : i_d_mtpa;
    assign i_q_fw = (speed > speed_base) ? sqrt(i_d_squared-i_q_squared**2) : i_q_mtpa;
    assign i_q_ref = (i_q_fw > i_m) ? i_m : i_q_fw;

endmodule