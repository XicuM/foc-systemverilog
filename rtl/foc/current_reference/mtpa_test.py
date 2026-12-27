import sys, os
sys.path.append(os.getcwd())
from tests.utils import *


def test_mtpa(): run('mtpa', 'foc/current_reference/mtpa.sv')


def mtpa_eq(i_s):
    lq = 0.390e-3
    ld = 0.233e-3
    flux = 0.0579827561
    x = flux/4/(lq-ld)/i_s
    angle = np.asin(x-np.sqrt(x**2+1/2))
    return i_s*np.sin(angle), i_s*np.cos(angle)


@cocotb.test
async def mtpa_tb(dut):

    # Define types
    current_t = Fix(cocotb.packages.current)
    angle_t = Fix(cocotb.packages.angle)

    # Debug the parameters
    debug(cocotb.packages.pmsm.LQ)
    debug(cocotb.packages.pmsm.LD)
    debug(cocotb.packages.pmsm.FLUX_PM)

    # Define signals
    i_s = np.linspace(0, 100, 500)
    i_d_py, i_q_py = mtpa_eq(i_s)
    angle = np.zeros_like(i_s)

    await Timer(1, 'ns')
    for i in range(10): debug(dut.MTPA_LUT[100*i])

    # Run the test
    for i in range(len(i_s)):
        current_t [dut.i_s] = i_s[i]
        await Timer(1, 'ns')
        angle[i] = 2*np.pi*angle_t[dut.i_angle_ref]

    i_d = i_s*np.sin(angle)
    i_q = i_s*np.cos(angle)
    plt.plot(i_d_py, i_q_py, 'r--')
    plt.plot(i_d, i_q)
    plt.xlabel('i_d')
    plt.ylabel('i_q')
    plt.title('MTPA Curve')
    plt.show()


if __name__ == "__main__":
    test_mtpa()