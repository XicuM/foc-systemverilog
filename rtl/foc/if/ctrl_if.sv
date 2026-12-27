`include "../foc.svh"
`include "../../math/float/float.svh"
`include "../../math/float/float_to_fixed.sv"

// Control interface
interface ctrl_if #(
    type data_t = logic [11:0],
    parameter DATA_F = 8
);
    // -----------------------------------------------------------------
    // Speed controller   

    data_t speed_kp;    float_t f_speed_kp;
    data_t speed_ki;    float_t f_speed_ki;
    data_t speed_kaw;   float_t f_speed_kaw;

    float_to_fixed #(speed::t) inst_speed_kp    (f_speed_kp,  speed_kp);
    float_to_fixed #(speed::t) inst_speed_ki    (f_speed_ki,  speed_ki);
    float_to_fixed #(speed::t) inst_speed_kaw   (f_speed_kaw, speed_kaw);

    // -----------------------------------------------------------------
    // D-current controller   

    data_t dcurr_kp;    float_t f_dcurr_kp;
    data_t dcurr_ki;    float_t f_dcurr_ki;
    data_t dcurr_kaw;   float_t f_dcurr_kaw;

    float_to_fixed #(current::t) inst_dcurr_kp  (f_dcurr_kp,  dcurr_kp);
    float_to_fixed #(current::t) inst_dcurr_ki  (f_dcurr_ki,  dcurr_ki);
    float_to_fixed #(current::t) inst_dcurr_kaw (f_dcurr_kaw, dcurr_kaw);

    // -----------------------------------------------------------------
    // Q-current controller     

    data_t qcurr_kp;    float_t f_qcurr_kp;
    data_t qcurr_ki;    float_t f_qcurr_ki;
    data_t qcurr_kaw;   float_t f_qcurr_kaw;

    float_to_fixed #(current::t) inst_qcurr_kp  (f_qcurr_kp,  qcurr_kp);
    float_to_fixed #(current::t) inst_qcurr_ki  (f_qcurr_ki,  qcurr_ki);
    float_to_fixed #(current::t) inst_qcurr_kaw (f_qcurr_kaw, qcurr_kaw);
    
    // -----------------------------------------------------------------
    // Field weakening controller

    data_t fw_kp;   float_t f_fw_kp;
    data_t fw_ki;   float_t f_fw_ki;
    data_t fw_kaw;  float_t f_fw_kaw;

    float_to_fixed #(voltage::t) inst_fw_kp     (f_fw_kp,  fw_kp);
    float_to_fixed #(voltage::t) inst_fw_ki     (f_fw_ki,  fw_ki);
    float_to_fixed #(voltage::t) inst_fw_kaw    (f_fw_kaw, fw_kaw);

    // -----------------------------------------------------------------
    // Modports for interface

    modport reader(
        input speed_kp,     input speed_ki,     input speed_kaw,
        input dcurr_kp,     input dcurr_ki,     input dcurr_kaw,
        input qcurr_kp,     input qcurr_ki,     input qcurr_kaw,
        input fw_kp,        input fw_ki,        input fw_kaw
    );

    modport writer(
        output f_speed_kp,  output f_speed_ki,  output f_speed_kaw,
        output dcurr_kp,    output dcurr_ki,    output dcurr_kaw,
        output qcurr_kp,    output qcurr_ki,    output qcurr_kaw,
        output fw_kp,       output fw_ki,       output fw_kaw
    );

endinterface