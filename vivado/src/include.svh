`ifndef INCLUDES_SVH
`define INCLUDES_SVH

// ---------------------------------------------------------------------
// MACROS

// Active modules
`define MTPA_ACTIVE         1                   // MTPA controller active
`define FW_ACTIVE           0                   // Field weakening active
`define TORQUE_LIM_ACTIVE   1                   // Torque limiter active
`define VOLTAGE_LIM_ACTIVE  1                   // Voltage limiter active
`define SPEED_CTRL_ACTIVE   1                   // Speed controller active
`define TORQUE_CTRL_ACTIVE  1                   // Torque controller active

// Timing parameters
`define CLK_FREQ            100e6;              // 100 MHz
`define TS                  6.25e-5             // Sampling time [s]
`define MAX_LATENCY         `TS/100             // Maximum latency [s]
`define DEADTIME            1.0e-6              // Dead time [s]

// Functions
`define SAT(x, min, max)    ((x > max) ? max : (x < min) ? min : x)
`define ABS(x)              ((x < 0) ? -x : x)
`define SGN(x)              ((x < 0) ? -1 : 1)
`define DOUBLE(data_t)      logic signed [2*$bits(data_t)-1:0]
`define CONCAT(d1_t, d2_t)  logic [($bits(d1_t)+$bits(d2_t))-1:0]
`define FIXED(x, f_bits)    int'(x*(1<<f_bits))

// ---------------------------------------------------------------------
// PHYSICAL TYPES AND CONSTANTS

// Macros for defining physical types

`define PHYSICAL_SIGNED_T(name, max, res) \
    package name; \
        parameter real MAX = max; \
        parameter real RES = res; \
        parameter F = $clog2(int'(1/RES)); \
        parameter N = 1+F+$clog2(int'($ceil(MAX))); \
        typedef logic signed [N-1:0] t; \
    endpackage;

`define PHYSICAL_UNSIGNED_T(name, max, res) \
    package name; \
        parameter real MAX = max; \
        parameter real RES = res; \
        parameter F = $clog2(int'(1/RES)); \
        parameter N = F+$clog2(int'($ceil(MAX))); \
        typedef logic [N-1:0] t; \
    endpackage;

`define PHYSICAL_CONSTANT(name, pkg, value) \
    pkg::t name = `FIXED(value, pkg::F);

// Define physical types
`PHYSICAL_SIGNED_T  (voltage, 1200.0/$sqrt(3), 0.1)         // Voltage [V]
`PHYSICAL_SIGNED_T  (current, 150.0, 0.1)                   // Current [A]
`PHYSICAL_SIGNED_T  (torque, 50.0, 0.1)                     // Torque [Nm]
`PHYSICAL_SIGNED_T  (speed, 25000.0, 1.0)                   // Speed [min^-1] TODO: Cambiar por rad/s
`PHYSICAL_SIGNED_T  (angle, 1, 0.0001)                      // Angle [no units]
`PHYSICAL_UNSIGNED_T(duty_cycle, 1.0, 0.001)                // Duty cycle [0-1]
`PHYSICAL_UNSIGNED_T(timestep, 1200.0/$sqrt(3), 0.1)        // Timestep [s]
`PHYSICAL_UNSIGNED_T(soc, 1.0, 0.01)                        // State of charge [0-1]

`PHYSICAL_SIGNED_T  (resistance, 0.5, 0.1)                  // Resistance [Ohm]
`PHYSICAL_SIGNED_T  (inductance, 0.001, 0.1)                // Inductance [H]
`PHYSICAL_UNSIGNED_T(pair_poles, 4, 0.1)                    // Number of poles
`PHYSICAL_SIGNED_T  (flux, 0.1, 0.1)                        // Flux linkage [Wb]
`PHYSICAL_SIGNED_T  (inertia, 0.01, 0.1)                    // Moment of inertia [kg*m^2]
`PHYSICAL_SIGNED_T  (friction, 0.1, 0.1)                    // Friction coefficient [Nm/(rad/s)]

// Motor parameters
package mtr;
    `PHYSICAL_CONSTANT(RS, resistance, 0.5)         // Stator resistance [Ohm]
    `PHYSICAL_CONSTANT(LD, inductance, 0.001)       // D-axis inductance [H]
    `PHYSICAL_CONSTANT(LQ, inductance, 0.001)       // Q-axis inductance [H]
    `PHYSICAL_CONSTANT(PP, pair_poles, 4)           // Number of poles
    `PHYSICAL_CONSTANT(FLUX, flux, 0.1)             // Flux linkage [Wb]
    `PHYSICAL_CONSTANT(J, inertia, 0.1)             // Moment of inertia [kg*m^2]
    `PHYSICAL_CONSTANT(B, friction, 0.1)            // Friction coefficient [Nm/(rad/s)]
    `PHYSICAL_CONSTANT(T_L, torque, 3)              // Load torque [Nm]
endpackage

// Inverter parameters
package inv;
    `PHYSICAL_CONSTANT(VDC, voltage, 1200.0/$sqrt(3))  // DC link voltage [V]
    `PHYSICAL_CONSTANT(TSW, timestep, 6.25e-5)         // Switching period [s]
    `PHYSICAL_CONSTANT(TDEAD, timestep, 1.0e-6)        // Dead time [s]
endpackage

`endif