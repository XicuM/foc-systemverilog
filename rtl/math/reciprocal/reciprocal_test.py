import sys, os
sys.path.append(os.getcwd())
from tests.utils import *


def test_reciprocal_lut():
    run('reciprocal', 'math/reciprocal/reciprocal_lut.sv')


@cocotb.test
async def reciprocal_tb(dut):
   
    # Define FixedPoint types
    input_t = Fix(1, bits(dut.i), int(dut.INPUT_F.value))
    output_t = Fix(1, bits(dut.o), int(dut.OUTPUT_F.value))

    # Create input and output
    print('MIN:', min_val := int(dut.MIN.value))
    print('MAX:', max_val := int(dut.MAX.value))
    t = np.arange(0, 50, 0.01)
    x = np.linspace(min_val, max_val, len(t))
    y = np.zeros_like(t)

    # Print local parameters
    Timer(1, 'ns')
    debug(dut.DEPTH)
    for i in range(int(dut.DEPTH.value)):
        debug(dut.LUT[i])

    # Run test
    for i in range(len(x)):
        input_t [dut.i] = x[i]
        await Timer(1, 'ns')
        y[i] = output_t [dut.o]

    # Plot results
    plt.subplot(2, 1, 1)
    plt.plot(t, x)
    plt.subplot(2, 1, 2)
    plt.plot(t, y)
    plt.suptitle('Reciprocal Unit Test')
    plt.show()

if __name__ == '__main__': test_reciprocal_lut()