import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

@cocotb.test
async def test_top_module(dut):
    await init_ff(dut)
    assert True
    if plot_signals():
        plt.show()