from tkinter import N
import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_prerotation(): run('prerotation', 'math/transforms')

@cocotb.test
async def prerotation_tb(dut):

    # Define fixed point types
    vector_t = Fix(1, bits(dut.x_in), 12)
    angle_t  = Fix(1, bits(dut.z_in), bits(dut.z_in))

    # Define signals
    t = np.arange(0, 2, 0.01)
    n = len(t)
    x_in, y_in = np.cos(2*np.pi*t), np.sin(2*np.pi*t)
    z_in = (t+0.5) % 1 - 0.5
    x_out, y_out, z_out = np.zeros(n), np.zeros(n), np.zeros(n)

    # Dump signals
    for i in range(n):
        vector_t [dut.x_in] = x_in[i]
        vector_t [dut.y_in] = y_in[i]
        angle_t  [dut.z_in] = z_in[i]
        await Timer(1, 'ns')
        x_out[i] = vector_t [dut.x_out]
        y_out[i] = vector_t [dut.y_out]
        z_out[i] = angle_t  [dut.z_out]
        
    if plot_signals():

        plt.subplot(2, 1, 1)
        plt.step(t, x_in, where='post')
        plt.step(t, y_in, where='post')
        plt.step(t, z_in, where='post')
        plt.suptitle('Input vector')

        plt.subplot(2, 1, 2)
        plt.step(t, x_out, where='post')
        plt.step(t, y_out, where='post')
        plt.step(t, z_out, where='post')
        plt.suptitle('Output vector')

        plt.show()

if __name__ == "__main__": test_prerotation()
