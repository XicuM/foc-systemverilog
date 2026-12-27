from matplotlib import axes, lines
import sys, os
sys.path.append(os.getcwd())
from tests.utils import *
from matplotlib.patches import Circle


def test_current_ref_no_mtpa_no_fw(): 
    run('current_reference', 'foc/current_reference/current_reference.sv', 
        parameters={'MTPA_ACTIVE': 0, 'FW_ACTIVE': 0})
    
def test_current_ref_mtpa_no_fw(): 
    run('current_reference', 'foc/current_reference/current_reference.sv', 
        parameters={'MTPA_ACTIVE': 1, 'FW_ACTIVE': 0})
    
def test_current_ref_no_mtpa_fw():
    run('current_reference', 'foc/current_reference/current_reference.sv', 
        parameters={'MTPA_ACTIVE': 0, 'FW_ACTIVE': 1})
    
def test_current_ref_mtpa_fw():
    run('current_reference', 'foc/current_reference/current_reference.sv', 
        parameters={'MTPA_ACTIVE': 1, 'FW_ACTIVE': 0})


@cocotb.test
async def current_ref_tb(dut):
    N = 200
    I_S_MAX = 60

    # Fixed point types
    torque_t  = Fix(1, dut.trq_ref.value.n_bits, 4)
    voltage_t = Fix(1, dut.v_phase_max.value.n_bits, 4)
    current_t = Fix(1, dut.i_d_ref.value.n_bits, 10)

    # Input signals
    trq_ref = np.linspace(0, 30, N)
    i_d_ref, i_q_ref = np.zeros_like(trq_ref), np.zeros_like(trq_ref)
    v_m = np.zeros_like(trq_ref)

    # Deactivate the registers
    Logic()[dut.clk_i] = 0
    Logic()[dut.nrst_i] = 0
    Logic()[dut.en_i] = 0

    # Dump values
    voltage_t[dut.v_phase_max] = 600/np.sqrt(3)
    voltage_t[dut.v_m] = 0
    for i in range(N):
        torque_t[dut.trq_ref] = trq_ref[i]
        await Timer(1, 'ns')
        i_d_ref[i] = current_t[dut.i_d_ref]
        i_q_ref[i] = current_t[dut.i_q_ref]
        
    # Plot results
    _, ax = plt.subplots(1, 2, figsize=(10, 5))
    ax[0].plot(trq_ref, v_m)
    ax[0].set_xlabel('torque_ref [Nm]')
    ax[0].set_ylabel('Voltage Magnitude [V]')
    ax[0].grid()

    ax[1].add_patch(
        Circle((0, 0), I_S_MAX, fill=False, color='r', linestyle='dashed'))
    ax[1].plot(i_d_ref, i_q_ref)
    ax[1].set_xlabel('i_d [A]')
    ax[1].set_ylabel('i_q [A]')
    ax[1].grid()
    plt.show()
