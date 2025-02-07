from vivado.tests.utils import *

def test_triangle_wave(): run('triangle_wave', 'foc/svpwm/triangle_wave.sv')

@cocotb.test
@init_ff
async def triangle_wave_tb(dut):

    # Define signals
    f = FixedPoint(0)
    t = range(200)

    # Dump signals
    output = []
    for _ in t:
        await Timer(2, units='ns')
        output.append(f.from_unsigned(dut.out))
    
    # Plot signals
    if plot_signals():
        plt.step(t, output, where='post')
        plt.title('Triangular wave')
        plt.show()