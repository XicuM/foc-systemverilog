from vivado.tests.utils import *

def test_sector_selector(): run('sector_selector', 'foc/svpwm')

@cocotb.test
async def sector_selector_tb(dut):
    fp = FixedPoint(8)

    # Define signals
    t = np.arange(0, 4*np.pi, 0.1)
    v_alpha, v_beta = np.sin(t), np.sin(t-2*np.pi/3)
    sector = np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        dut.v_alpha.value = fp.to_signed(v_alpha[i])
        dut.v_beta.value = fp.to_signed(v_beta[i])
        await Timer(1, units='ns')
        sector[i] = int(dut.sector)/10

    if plot_signals():
        plt.step(t, v_alpha, where='post')
        plt.step(t, v_beta, where='post')
        plt.step(t, sector, where='post')
        plt.title('Sector Selector Test')
        plt.show()