import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_sqrt_cordic(): run('sqrt', 'math/sqrt/sqrt_cordic.sv')
def test_sqrt_lut():    run('sqrt', 'math/sqrt/sqrt_lut.sv')

@cocotb.test
async def sqrt_tb(dut):
    Timer(1, 'ns')
    input_t = Fix(1, bits(dut.i), dut.INPUT_F.value.to_unsigned())
    output_t = Fix(1, bits(dut.o), dut.OUTPUT_F.value.to_unsigned())

    # Define signals
    x = np.linspace(0, 25, 256)
    y = np.zeros_like(x)

    # Dump signals
    await Timer(1, 'ns')
    for i in range(len(x)):
        input_t [dut.i] = x[i]
        await Timer(1, 'ns')
        y[i] = output_t [dut.o]

    if plot_signals():
        plt.step(x, y, where='post')
        plt.step(x, np.sqrt(x), where='post')
        plt.step(x, np.abs(y-np.sqrt(x)), where='post')
        plt.title('Square Root Test')
        plt.grid()
        plt.legend(['Golden', 'RTL', 'Error'])
        plt.show()


if __name__ == "__main__": test_sqrt_lut()