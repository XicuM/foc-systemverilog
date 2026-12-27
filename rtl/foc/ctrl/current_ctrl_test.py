import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_current_ctrl():
    run('current_ctrl_tb', 'foc/ctrl/current_ctrl.sv')

@cocotb.test
async def current_ctrl_tb(dut):
    await init_ff(dut)

    # Define types
    speed_t   = Fix(cocotb.packages.speed)
    current_t = Fix(cocotb.packages.current)
    voltage_t = Fix(cocotb.packages.voltage)
    float_t   = Float32()

    # Parameters
    t0 = 10
    tf = 200
    dt = 0.1
    k = 1
    Tf = 10

    # D-controller parameters
    float_t [dut.ctrl.dcurr_kp]  = 1.5
    float_t [dut.ctrl.dcurr_ki]  = 0.1
    float_t [dut.ctrl.dcurr_kaw] = 0

    # Q-controller parameters
    float_t [dut.ctrl.dcurr_kp]  = 1.5
    float_t [dut.ctrl.dcurr_ki]  = 0.1
    float_t [dut.ctrl.dcurr_kaw] = 0

    # Define plant
    class FirstOrderSystem:
        def __init__(self, dt, k, Tf):
            self.k = k
            self.a = dt/(dt+Tf)
            self.dt = dt
            self.y = 0

        def reset(self):
            self.y = 0

        def update(self, x):
            self.y += self.k*self.a*x - self.a*self.y
            return self.y

    plant = FirstOrderSystem(0.1, k, Tf)

    # Define the input signal
    t = np.arange(0, tf, dt)
    r = np.append(np.zeros(int(t0/dt)), np.ones(int((tf-t0)/dt)))

    # Open loop response
    ol = [plant.update(r[i]) for i in range(len(t))]
    
    # Closed loop response
    plant.reset()
    cl = np.zeros(len(t))
    for i, t_i in enumerate(t):
        if t_i < t0: continue
        await FallingEdge(dut.clk_i)
        current_t [dut.i_d_ref] = r[i]
        current_t [dut.i_q_ref] = cl[i-1]
        await RisingEdge(dut.clk_i)
        u = voltage_t [dut.v_d]
        u = voltage_t [dut.v_q]
        cl[i] = plant.update(u)

    if plot_signals():
        plt.subplot(2, 1, 1)
        plt.step(t, ol, where='post')
        plt.title('Open loop response')
        
        plt.subplot(2, 1, 2)
        plt.step(t, cl, where='post')
        plt.title('Closed loop response')

        plt.show()

if __name__ == '__main__': test_current_ctrl()