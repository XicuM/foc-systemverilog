from cProfile import label
import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_space_vector():
    run('space_vector', 'foc/space_vector/space_vector.sv')

@cocotb.test
async def space_vector_tb(dut):
    V_DC = 500
    V_AC = 500/ np.sqrt(3)

    voltage_t    = Fix(cocotb.packages.voltage)
    duty_cycle_t = Fix(cocotb.packages.duty_cycle)

    t = np.linspace(0, 4*np.pi, 1000)
    v_alpha = V_AC*np.sin(t)
    v_beta = V_AC*np.cos(t)
    da = np.zeros_like(t)
    db = np.zeros_like(t)
    dc = np.zeros_like(t)
    sector = np.zeros_like(t)

    voltage_t [dut.v_dc] = V_DC
    for i in range(len(t)):
        voltage_t [dut.v_alpha] = v_alpha[i]
        voltage_t [dut.v_beta]  = v_beta[i]
        await Timer(1, 'ns')

        # Read the duty cycles
        da[i] = duty_cycle_t [dut.da]
        db[i] = duty_cycle_t [dut.db]
        dc[i] = duty_cycle_t [dut.dc]
        sector[i] = int(dut.sector.value)

    if plot_signals():
        plt.subplot(2, 1, 1)
        plt.plot(t, v_alpha, label='v_alpha')
        plt.plot(t, v_beta, label='v_beta')
        plt.plot(t, V_AC*sector/10, label='sector')
        plt.title('Input Voltages')
        plt.xlabel('Time (s)')
        plt.ylabel('Voltage (V)')
        plt.legend()
        plt.grid()

        plt.subplot(2, 1, 2)
        plt.plot(t, da, label='da')
        plt.plot(t, db, label='db')
        plt.plot(t, dc, label='dc')
        plt.title('Duty Cycles')
        plt.xlabel('Time (s)')
        plt.ylabel('Duty Cycle')
        plt.legend()
        plt.grid()
        
        plt.tight_layout()
        plt.show()

if __name__ == "__main__": test_space_vector()