from vivado.tests.utils import *

def test_magnitude(): run('magnitude', 'math/magnitude.sv')

# @cocotb.test
async def magnitude_tb(dut):
    
    # Define parameters
    FRACTIONAL_BITS = 14
    fp = FixedPoint(FRACTIONAL_BITS)
    ACCURACY = 2

    def logs(dut, case):
        dut._log.info(f'\nTEST CASE {case}:')
        scaling_factor = int(dut.SCALING_FACTOR)/(1<<FRACTIONAL_BITS)
        x_values = [int(x)/(1<<FRACTIONAL_BITS) for x in dut.x.value]
        y_values = [int(y)/(1<<FRACTIONAL_BITS) for y in dut.y.value]
        out_value = fp.from_signed(dut.out)
        dut._log.info(f'Scaling factor: {scaling_factor}')
        dut._log.info(f'x in each iteration: {x_values}')
        dut._log.info(f'y in each iteration: {y_values}')
        dut._log.info(f'Result: {out_value}')

    # Test case 1
    dut.x_in.value = fp.to_signed(1)
    dut.y_in.value = fp.to_signed(0)
    await Timer(1, units='ns')
    logs(dut, 1)
    out = round(fp.from_signed(dut.out), ACCURACY)
    assert out == 1

    # Test case 2
    dut.x_in.value = fp.to_signed(0)
    dut.y_in.value = fp.to_signed(1)
    await Timer(5, units='ns')
    logs(dut, 2)
    out = round(fp.from_signed(dut.out), ACCURACY)
    assert out == 1

    # Test case 3
    dut.x_in.value = fp.to_signed(1)
    dut.y_in.value = fp.to_signed(1)
    await Timer(5, units='ns')
    logs(dut, 3)
    out = round(fp.from_signed(dut.out), ACCURACY)
    assert out == round(np.sqrt(2), ACCURACY)

    # Test case 4
    dut.x_in.value = fp.to_signed(-1)
    dut.y_in.value = fp.to_signed(1)
    await Timer(5, units='ns')
    logs(dut, 4)
    out = round(fp.from_signed(dut.out), ACCURACY)
    assert out == round(np.sqrt(2), ACCURACY)

    # Test case 5
    dut.x_in.value = fp.to_signed(-4)
    dut.y_in.value = fp.to_signed(-3)
    await Timer(5, units='ns')
    logs(dut, 5)
    out = round(fp.from_signed(dut.out), ACCURACY)
    assert out == 5


@cocotb.test
async def signals(dut):
    fp = FixedPoint(10)

    # Define signals
    t = np.arange(0, 10*np.pi, 0.1)
    x, y = t*np.cos(t)/2, t*np.sin(t)/2
    m = np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        dut.x_in.value = fp.to_signed(x[i])
        dut.y_in.value = fp.to_signed(y[i])
        await Timer(1, units='ns')
        m[i] = fp.from_signed(dut.out)

    if plot_signals():
        plt.step(t, x, where='post')
        plt.step(t, y, where='post')
        plt.step(t, m, where='post')
        plt.title('Magnitude Test')
        plt.show()