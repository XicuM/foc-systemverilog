from cProfile import label
import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_cordic_rotation(): run('cordic_rotation', 'math/transforms')

@cocotb.test
async def signals(dut):

    # Define fixed point types
    vector_t = Fix(1, bits(dut.x_in), 13)
    angle_t = Fix(1, bits(dut.z_in), bits(dut.z_in))

    # Define signals
    t = np.arange(0, 2, 0.01)
    n = len(t)
    x_in, y_in = np.cos(2*np.pi*t), np.sin(2*np.pi*t)
    z_in = (t+0.5) % 1 - 0.5
    x_out, y_out, z_out = np.zeros(n), np.zeros(n), np.zeros(n)

    # Log local parameters
    await Timer(1, 'ns')
    dut._log.info(f'SCALING_FACTOR = {int(dut.SCALING_FACTOR.value)/(1<<12)}')
    for i, value in enumerate(dut.ATAN_TABLE.value):
        dut._log.info(f'ATAN_TABLE[{i}] = {value}')

    # Dump signals
    for i in range(len(t)):
        angle_t  [dut.z_in] = z_in[i] 
        vector_t [dut.x_in] = x_in[i]
        vector_t [dut.y_in] = y_in[i]
        await Timer(1, 'ns')
        x_out[i] = vector_t [dut.x_out]
        y_out[i] = vector_t [dut.y_out]
        z_out[i] =  angle_t [dut.z_out]
    
    if plot_signals():

        # Plot inputs
        plt.subplot(2, 1, 1)
        plt.step(t, x_in, where='post', label='x_in')
        plt.step(t, y_in, where='post', label='y_in')
        plt.step(t, z_in, where='post', label='z_in')
        plt.title('Inputs')
        plt.legend()
        
        # Plot outputs
        plt.subplot(2, 1, 2)
        plt.step(t, x_out, where='post', label='x_out')
        plt.step(t, y_out, where='post', label='y_out')
        plt.step(t, z_out, where='post', label='z_out')
        plt.title('Outputs')
        plt.legend()

        plt.suptitle('Park Transform Test')
        plt.show()

if __name__ == '__main__': test_cordic_rotation()