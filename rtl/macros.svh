`ifndef MACROS_SVH
`define MACROS_SVH

`define PI                  3.14159265358979323846

// Basic math functions
`define MAX(a, b)           ((a > b) ? a : b)
`define MIN(a, b)           ((a < b) ? a : b)
`define SAT(x, min, max)    ((x > max) ? max : (x < min) ? min : x)
`define ABS(x)              ((x < 0) ? -x : x)
`define SGN(x)              ((x < 0) ? -1 : 1)

// Fixed point math
`define FIXED(x, f_bits)    (int'(x*(1<<f_bits)))
`define REAL(x, f_bits)     (real'(x)/(1<<f_bits))

// Double range: 2*N-1 bits (signed)
`define DOUBLE(data_t)      logic signed [2*($bits(data_t)-1):0]

// Macro to define a FSM state register
`define fsm_reg(state_t, state, next) \
    state_t state, next; \
    always_ff @(posedge clk_i) \
        if (nrst_i) next <= state'(0); \
        else next <= state;

// Macro to define a counter register
`define cnt_reg(cnt, enable, min, max) \
    always_ff @(posedge clk_i) \
        if (nrst_i) cnt <= min; \
        else (enable) cnt <= (cnt==max)? min : (cnt + 'b1);

// Macro to define a selector with 4 registers (limitation: only one per module)
`define sel4_reg(_dtype, _din, _dout) \
    _dtype regs [3:0]; \
    always_ff @(posedge clk_i) \
        if (!nrst_i) regs <= '{default: '0};  \
        else if (en_i) regs[sel_i] <= _din; \
    assign _dout = regs[sel_i];

`endif
