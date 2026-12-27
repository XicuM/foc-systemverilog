`include "../foc.svh"
`include "../../math/float/float.svh"
`include "../../math/float/fixed_to_float.sv"

interface monitor_if();

    speed::t   speed_meas;  float f_speed_meas;     // Measured speed
    current::t dcurr_ref;   float f_dcurr_ref;      // Reference D-current
    current::t dcurr_meas;  float f_dcurr_meas;     // Measured D-current
    current::t qcurr_ref;   float f_qcurr_ref;      // Reference Q-current
    current::t qcurr_meas;  float f_qcurr_meas;     // Measured Q-current

    // Fixed to float conversion
    fixed_to_float #(speed::t)   inst_speed_meas (speed_meas, f_speed_meas);
    fixed_to_float #(current::t) inst_dcurr_ref  (dcurr_ref,  f_dcurr_ref);
    fixed_to_float #(current::t) inst_dcurr_meas (dcurr_meas, f_dcurr_meas);
    fixed_to_float #(current::t) inst_qcurr_ref  (qcurr_ref,  f_qcurr_ref);
    fixed_to_float #(current::t) inst_qcurr_meas (qcurr_meas, f_qcurr_meas);

    modport reader(
        input f_speed_meas,
        input f_dcurr_ref,
        input f_dcurr_meas,
        input f_qcurr_ref,
        input f_qcurr_meas
    );

    modport writer(
        output speed_ref,
        output speed_meas,
        output dcurr_ref,
        output dcurr_meas,
        output qcurr_ref,
        output qcurr_meas
    );

endinterface