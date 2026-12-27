import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_triangle_wave(): 
    run('triangle_wave', 'foc/pwm/triangle_wave.sv')

@cocotb.test
async def triangle_wave_tb(dut):
    await init_ff(dut)

    # Define signals
    t = range(200)

    # Dump signals
    output = []
    for _ in t:
        await Timer(2, 'ns')
        output.append(int(dut['out'].value))
    
    # Plot signals
    if plot_signals():
        plt.step(t, output, where='post')
        plt.title('Triangular wave')
        plt.show()

if __name__ == "__main__": test_triangle_wave()