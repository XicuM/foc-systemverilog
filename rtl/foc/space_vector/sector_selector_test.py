import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_sector_selector(): 
    run('sector_selector', 'foc/space_vector/sector_selector.sv')

@cocotb.test
async def sector_selector_tb(dut):
    voltage_t = Fix(cocotb.packages.voltage)

    # Define signals
    t = np.arange(0, 4*np.pi, 0.1)
    v_alpha, v_beta = np.sin(t), np.sin(t-2*np.pi/3)
    sector = np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        voltage_t [dut.v_alpha] = v_alpha[i]
        voltage_t [dut.v_beta]  = v_beta[i]
        await Timer(1, 'ns')
        sector[i] = int(dut.sector)/10

    if plot_signals():
        plt.step(t, v_alpha, where='post')
        plt.step(t, v_beta, where='post')
        plt.step(t, sector, where='post')
        plt.title('Sector Selector Test')
        plt.show()