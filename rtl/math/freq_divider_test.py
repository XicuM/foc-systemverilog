import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_freq_divider(): 
    run('freq_divider', 'math/freq_divider.sv', parameters={'N': 6250})


@cocotb.test
async def freq_divider_tb(dut):
    await init_ff(dut)
    N = 7000

    # Dump signals
    clk = []
    ctrl_clk = []
    for _ in range(N):
        await Timer(1, 'ns')
        await RisingEdge(dut.clk_i)
        clk.append(int(dut.clk_i.value))
        ctrl_clk.append(int(dut.clk_o.value))
        await FallingEdge(dut.clk_i)
        clk.append(int(dut.clk_o.value))
        ctrl_clk.append(int(dut.clk_o.value))

    if plot_signals():
        plt.step(range(2*N), clk, where='post')
        plt.step(range(2*N), ctrl_clk, where='post')
        plt.title('Frequency divider')
        plt.show()


if __name__ == "__main__": test_freq_divider()
