`include "../../include.svh"

// Control interface
interface ctrl_if #(
    type data_t = logic [7:0],
    parameter DATA_F = 4
);
    // Speed controller    
    data_t speed_kp     = `FIXED(0.1,       DATA_F);    // Proportional gain
    data_t speed_ki     = `FIXED(0.01*`TS,  DATA_F);    // Integral gain
    data_t speed_kaw    = `FIXED(0.0,       DATA_F);    // Anti-windup gain

    // D-current controller     
    data_t dcurr_kp     = `FIXED(0.1,       DATA_F);    // Proportional gain
    data_t dcurr_ki     = `FIXED(0.01*`TS,  DATA_F);    // Integral gain
    data_t dcurr_kaw    = `FIXED(0.0,       DATA_F);    // Anti-windup gain

    // Q-current controller     
    data_t qcurr_kp     = `FIXED(0.1,       DATA_F);    // Proportional gain
    data_t qcurr_ki     = `FIXED(0.01*`TS,  DATA_F);    // Integral gain
    data_t qcurr_kaw    = `FIXED(0.0,       DATA_F);    // Anti-windup gain

    // Field weakening controller
    data_t fw_kp        = `FIXED(0.1,       DATA_F);    // Proportional gain
    data_t fw_ki        = `FIXED(0.01*`TS,  DATA_F);    // Integral gain
    data_t fw_kaw       = `FIXED(0.0,       DATA_F);    // Anti-windup gain

endinterface