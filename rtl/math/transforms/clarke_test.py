import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_clarke(): run('clarke', 'math/transforms/clarke.sv', waves=True)

@cocotb.test
async def clarke_tb(dut):
    data_t = Fix(1, bits(dut.a), 4)

    # Define signals
    t = np.arange(0, 4*np.pi, 0.1)
    a, b = 3*np.cos(t), 3*np.cos(t-2*np.pi/3)
    alpha, beta = np.zeros(len(t)), np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        data_t[dut.a] = a[i]
        data_t[dut.b] = b[i]
        await Timer(1, 'ns')
        alpha[i] = data_t[dut.alpha]
        beta[i] = data_t[dut.beta]
    
    if plot_signals():

        # Plot inputs
        plt.subplot(2, 1, 1)
        plt.step(t, a, where='post')
        plt.step(t, b, where='post')
        plt.title('Inputs')
        plt.legend(['a', 'b'])
        
        # Plot outputs
        plt.subplot(2, 1, 2)
        plt.step(t, alpha, where='post')
        plt.step(t, beta, where='post')
        plt.title('Outputs')
        plt.legend(['alpha', 'beta'])

        plt.suptitle('Clarke Transform Test')
        plt.show()

if __name__ == '__main__': test_clarke()
