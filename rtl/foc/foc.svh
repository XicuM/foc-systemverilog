`ifndef FOC_SVH
`define FOC_SVH

// ---------------------------------------------------------------------
// Timing parameters

package timing;
    parameter int  CLK_FREQ         = 100e6;    // Clock frequency [Hz]
    parameter real FS               = 16e3;     // Sampling frequency [Hz]
    parameter real FOC_CALC         = 0.01;     // Fraction of cycles dedicated to FOC calculation
    parameter real DEADTIME         = 1.0e-1;   // Dead time for switching [s]
    parameter int  CYCLES_TS        = $rtoi(CLK_FREQ/FS);
    parameter int  CYCLES_FOC_CALC  = $rtoi(CLK_FREQ/FS*FOC_CALC);
    parameter int  CYCLES_DEADTIME  = $rtoi(CLK_FREQ*DEADTIME);
endpackage

// ---------------------------------------------------------------------
// Physical types 

`define PHYSICAL_T(name, sign, max, res) \
    package name; \
        // MAX: Maximum value \
        parameter real MAX = max; \
        // RES: Resolution \
        parameter real RES = res; \
        // F: Fractional bits (or integer bits if inverted) \
        parameter F = $clog2(int'(1/RES)); \
        // I: Integer bits (or fractional bits if inverted) \
        parameter I = $clog2(int'(MAX)); \
        // S: Sign bit \
        parameter S = sign; \
        // N: Total bits \
        parameter N = S+F+I; \
        // DEPTH: Number of discrete values \
        parameter DEPTH = 1<<N; \
        // t: Type definition \
        typedef logic signed [N-1:0] t; \
    endpackage;

`PHYSICAL_T(voltage,     1, 1200.0/$sqrt(3), 0.1)       // Voltage [V]
`PHYSICAL_T(current,     1, 120.0,           0.001)     // Current [A]
`PHYSICAL_T(torque,      1, 30.0,            0.1)       // Torque [Nm]
`PHYSICAL_T(speed,       1, 25000.0,         1.0)       // Speed [min^-1]
`PHYSICAL_T(angle,       1, 1.0,             0.0001)    // Angle [no units]
`PHYSICAL_T(duty_cycle,  0, 1.0, 1.0/timing::CYCLES_TS) // Duty cycle [0-1]
`PHYSICAL_T(timestep,    0, 1234,            0.1)       // Timestep [s]
`PHYSICAL_T(frequency,   0, 4.0,             0.1)       // Frequency [Hz]
`PHYSICAL_T(soc,         0, 1.0,             0.01)      // State of charge [0-1]

`PHYSICAL_T(resistance,  0, 0.5,             0.1)       // Resistance [Ohm]
`PHYSICAL_T(inductance,  0, 0.001,           0.1)       // Inductance [H]
`PHYSICAL_T(pole_pairs,  0, 4,               0.1)       // Number of poles
`PHYSICAL_T(flux,        0, 0.1,             0.000001)  // Flux linkage [Wb]
`PHYSICAL_T(inertia,     0, 0.01,            0.1)       // Moment of inertia [kg*m^2]
`PHYSICAL_T(friction,    0, 0.1,             0.1)       // Friction coefficient [Nm/(rad/s)]

// ---------------------------------------------------------------------
// PMSM and Inverter parameters

package pmsm;
    parameter real RS           = 0.5;          // Stator resistance [Ohm]
    parameter real LD           = 0.233;        // D-axis inductance [mH]
    parameter real LQ           = 0.390;        // Q-axis inductance [mH]
    parameter int  PP           = 4;            // Number of poles
    parameter real FLUX_PM      = 0.0579827561; // Flux linkage [Wb]
    parameter real J            = 0.1;          // Moment of inertia [kg*m^2]
    parameter real B            = 0.1;          // Friction coefficient [Nm/(rad/s)]
    parameter real T_L          = 3;            // Load torque [Nm]
    parameter real SPEED_MAX    = 10000;        // Maximum speed w/o Field Weakening [min^-1]
    parameter real SPEED_MAX_FW = 20000;        // Maximum speed w/  Field Weakening [min^-1]
endpackage

package inv;
    parameter real VDC_NOM      = 513;          // Nominal DC link voltage [V]
    parameter real VDC_MAX      = 600;          // Maximum DC link voltage [V]
    parameter real VDC_MIN      = 405;          // Minimum DC link voltage [V]
    parameter real I_S_MAX      = 60;           // Maximum current [A]
    parameter real TSW          = 6.25e-5;      // Switching period [s]
    parameter real TDEAD        = 1.0e-6;       // Dead time [s]
endpackage

`endif
