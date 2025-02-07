from vivado.tests.utils import *

def test_cordic_rotation(): run('cordic_rotation', 'math/transforms')

@cocotb.test
async def signals(dut):

    # Define fixed point types
    vector_t = FixedPoint(12)
    angle_t = FixedPoint(9)

    # Define signals
    t = np.arange(0, 2, 0.01)
    n = len(t)
    x_in, y_in = np.cos(2*np.pi*t), np.sin(2*np.pi*t)
    z_in = (t+0.5) % 1 - 0.5
    x_out, y_out, z_out = np.zeros(n), np.zeros(n), np.zeros(n)

    # Log local parameters
    dut._log.info(f'SCALING_FACTOR = {dut.SCALING_FACTOR.value/(1<<12)}')
    for i, value in enumerate(dut.ATAN_TABLE.value):
        dut._log.info(f'ATAN_TABLE[{i}] = {value}')

    # Dump signals
    for i in range(len(t)):
        dut.z_in.value =  angle_t.to_signed(z_in[i]) 
        dut.x_in.value = vector_t.to_signed(x_in[i])
        dut.y_in.value = vector_t.to_signed(y_in[i])
        await Timer(1, units='ns')
        x_out[i] = vector_t.from_signed(dut.x_out)
        y_out[i] = vector_t.from_signed(dut.y_out)
        z_out[i] =  angle_t.from_signed(dut.z_out)
    
    if plot_signals():

        # Plot inputs
        plt.subplot(2, 1, 1)
        plt.step(t, x_in, where='post')
        plt.step(t, y_in, where='post')
        plt.step(t, z_in, where='post')
        plt.title('Inputs')
        plt.legend(['x_in', 'y_in', 'z_in'])
        
        # Plot outputs
        plt.subplot(2, 1, 2)
        plt.step(t, x_out, where='post')
        plt.step(t, y_out, where='post')
        plt.step(t, z_out, where='post')
        plt.title('Outputs')
        plt.legend(['x_out', 'y_out', 'z_out'])

        plt.suptitle('Park Transform Test')
        plt.show()