import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_pi_controller():
    run('pi_controller', 'foc/ctrl/pi_controller.sv')

def test_pi_controller_antiwindup(): 
    run('pi_controller', 'foc/ctrl/pi_controller.sv', parameters={'ANTIWINDUP': 1})

@cocotb.test
async def pi_controller_tb(dut):
    await init_ff(dut)

    # Define types
    input_t = Fix(1, bits(dut.r), dut.INPUT_F.value.to_unsigned())
    output_t = Fix(1, bits(dut.u), dut.OUTPUT_F.value.to_unsigned())

    # Parameters
    t0 = 10
    tf = 200
    dt = 0.1
    k = 1
    Tf = 10

    # Controller parameters
    input_t [dut.kp] = 1.5
    input_t [dut.ki] = 0.1
    input_t [dut.kaw] = 0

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
        input_t [dut.r] = r[i]
        input_t [dut.y] = cl[i-1]
        await RisingEdge(dut.clk_i)
        u = output_t [dut.u]
        cl[i] = plant.update(u)

    if plot_signals():
        plt.subplot(2, 1, 1)
        plt.step(t, ol, where='post')
        plt.title('Open loop response')
        
        plt.subplot(2, 1, 2)
        plt.step(t, cl, where='post')
        plt.title('Closed loop response')

        plt.show()

if __name__ == '__main__': test_pi_controller()