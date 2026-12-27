import sys, os
sys.path.append(os.getcwd())
from tests.utils import *
from matplotlib.patches import Circle


def test_torque_equation(): 
    run('torque_equation', 'foc/current_reference/torque_equation.sv')


def torque_equation_ref2(trq, gamma, I_S_MAX):
    FLUX_PM = 0.0579827561
    DELTA_L = 0.233e-3 - 0.390e-3
    PP = 4
    i_q = np.linspace(0.1, I_S_MAX, len(gamma))
    i_d = np.zeros(len(gamma))
    i_s = np.zeros((len(trq), len(gamma)))
    new_gamma = gamma.copy()
    for i in range(len(trq)):
        for j in range(len(gamma)):
            i_d[j] = (2*trq[i]/(3*PP*i_q[j]) - FLUX_PM)/DELTA_L
            i_s[i, j] = np.sqrt(i_d[j]**2 + i_q[j]**2)
            if i_s[i, j] > I_S_MAX: i_s[i, j] = I_S_MAX
            new_gamma[j] = np.arctan2(i_q[j], i_d[j])
    return i_s, new_gamma

def torque_equation_ref(trq, gamma, I_S_MAX):
    FLUX_PM = 0.0579827561
    DELTA_L = 0.390e-3 - 0.233e-3
    PP = 4
    term1 = FLUX_PM/(2*DELTA_L*np.cos(gamma))
    term_1_sq = term1*term1
    term2 = 4/(3*PP*DELTA_L*np.sin(2*gamma))
    i_s = np.zeros((len(trq), len(gamma)))
    for i in range(len(trq)):
        for j in range(len(gamma)):
            if term1[j] > 0:
                i_s[i, j] = - np.sqrt(term_1_sq[j] - term2[j]*trq[i]) + term1[j]
            else:
                i_s[i, j] = np.sqrt(term_1_sq[j] - term2[j]*trq[i]) + term1[j]
            if i_s[i, j] > I_S_MAX: i_s[i, j] = np.nan
    #return i_s
    return term_1_sq

@cocotb.test
async def torque_equation_tb(dut):
    pkg = cocotb.packages
    N = 100
    I_S_MAX = 60*np.sqrt(2)
    
    # Fixed point types
    torque_t  = Fix(pkg.torque)
    angle_t = Fix(pkg.voltage)
    current_t = Fix(pkg.current)

    # Input signals
    torque = range(1, 31, 4)
    angle = np.linspace(0.01, np.pi-0.01, N)
    i_s = np.zeros((len(torque), N))

    # Dump values
    for i in range(len(torque)):
        for j in range(N):
            torque_t [dut.trq] = torque[i]
            angle_t [dut.gamma] = angle[j]
            await Timer(1,'ns')
            i_s [i, j] = current_t [dut.i_s]
            i_s [i, j] = current_t [dut.x]

    i_s_ref = torque_equation_ref(torque, angle, I_S_MAX)
    for i in range(len(torque)):
        plt.plot(i_s_ref[i]*np.cos(angle), i_s_ref[i]*np.sin(angle), marker='o')
        plt.plot(i_s[i]*np.cos(angle), i_s[i]*np.sin(angle), marker='x')

    plt.xlabel('i_d [A]')
    plt.ylabel('i_q [A]')
    plt.gca().add_patch(
        Circle((0, 0), I_S_MAX, fill=False, color='r', linestyle='dashed'))
    plt.grid()
    plt.legend(map(lambda x: str(x)+' Nm', torque))
    plt.show()


if __name__ == "__main__":
    test_torque_equation()