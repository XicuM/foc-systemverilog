from vivado.tests.utils import *

async def generate_100MHz_clock(dut):
    dut.clk_i.value = 0
    for _ in range(1000):
        await Timer(1, units='ns')
        dut.clk_i.value = not(dut.clk_i.value)

@cocotb.test
@init_ff
async def test_top_module(dut):
    await generate_100MHz_clock(dut)
    await Timer(1000, units='ns')
    assert True
    if plot_signals():
        plt.show()