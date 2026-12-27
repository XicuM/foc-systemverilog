import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_sine_lut(): run('sine_lut', 'math/sine_lut.sv')

@cocotb.test

async def sine_lut_tb(dut):

    # Define fixed point types
    angle_t = Fix(1, bits(dut.theta), bits(dut.theta))
    data_t = Fix(1, bits(dut.sine), bits(dut.sine)-1)
    
    # Define signals
    t = np.arange(0, 2, 0.01)
    theta = (t+0.5) % 1 - 0.5
    sine, cosine = np.zeros(len(t)), np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        angle_t [dut.theta] = theta[i]
        await Timer(2, 'ns')
        sine[i] = data_t [dut.sine]
        cosine[i] = data_t [dut.cosine]

    if plot_signals():
        
        plt.subplot(2, 1, 1)
        plt.step(t, theta, where='post')
        plt.legend(['Angle'])

        plt.subplot(2, 1, 2)
        plt.step(t, sine, where='post')
        plt.step(t, cosine, where='post')
        plt.legend(['Sine', 'Cosine'])

        plt.suptitle('Sine LUT Test')
        plt.show()

if __name__ == '__main__': test_sine_lut()