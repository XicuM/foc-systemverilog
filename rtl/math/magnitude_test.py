import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def magnitude_test(): run('magnitude', 'math/magnitude.sv')

# @cocotb.test
async def magnitude_tb(dut):
    
    # Define parameters
    FRACTIONAL_BITS = 14
    ACCURACY = 2
    data_t = Fix(1, bits(dut.x_in), FRACTIONAL_BITS)
    

    def logs(dut, case):
        dut._log.info(f'\nTEST CASE {case}:')
        scaling_factor = int(dut.SCALING_FACTOR)/(1<<FRACTIONAL_BITS)
        x_values = [int(x)/(1<<FRACTIONAL_BITS) for x in dut.x.value]
        y_values = [int(y)/(1<<FRACTIONAL_BITS) for y in dut.y.value]
        out_value = data_t [dut.out]
        dut._log.info(f'Scaling factor: {scaling_factor}')
        dut._log.info(f'x in each iteration: {x_values}')
        dut._log.info(f'y in each iteration: {y_values}')
        dut._log.info(f'Result: {out_value}')

    # Test case 1
    data_t [dut.x_in] = 1
    data_t [dut.y_in] = 0
    await Timer(1, 'ns')
    logs(dut, 1)
    assert round(data_t [dut.out], ACCURACY) == 1

    # Test case 2
    data_t [dut.x_in] = 0
    data_t [dut.y_in] = 1
    await Timer(5, 'ns')
    logs(dut, 2)
    assert round(data_t [dut.out], ACCURACY) == 1

    # Test case 3
    data_t [dut.x_in] = 1
    data_t [dut.y_in] = 1
    await Timer(5, 'ns')
    logs(dut, 3)
    assert round(data_t [dut.out], ACCURACY) == round(np.sqrt(2), ACCURACY)

    # Test case 4
    data_t[dut.x_in] = -1
    data_t[dut.y_in] = 1
    await Timer(5, 'ns')
    logs(dut, 4)
    assert round(data_t [dut.out], ACCURACY) == round(np.sqrt(2), ACCURACY)

    # Test case 5
    data_t[dut.x_in] = -4
    data_t[dut.y_in] = -3
    await Timer(5, 'ns')
    logs(dut, 5)
    assert round(data_t [dut.out], ACCURACY) == 5


@cocotb.test
async def signals(dut):
    data_t = Fix(1, bits(dut.x_in), 10)

    # Define signals
    t = np.arange(0, 10*np.pi, 0.1)
    x, y = t*np.cos(t)/2, t*np.sin(t)/2
    m = np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        data_t [dut.x_in] = x[i]
        data_t [dut.y_in] = y[i]
        await Timer(1, 'ns')
        m[i] = data_t [dut.out]

    if plot_signals():
        plt.step(t, x, where='post')
        plt.step(t, y, where='post')
        plt.step(t, m, where='post')
        plt.title('Magnitude Test')
        plt.show()

if __name__ == "__main__": magnitude_test()