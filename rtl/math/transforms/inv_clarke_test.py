import sys, os
sys.path.append(os.getcwd())
from tests.utils import *

def test_inv_clarke(): 
    run('inv_clarke', 'math/transforms/inv_clarke.sv')

@cocotb.test
async def inv_clarke_tb(dut):
    data_t = Fix(1, bits(dut.alpha), 7)

    # Define signals
    t = np.arange(0, 4*np.pi, 0.1)
    alpha, beta = np.cos(t), np.sin(t)
    a, b, c = np.zeros(len(t)), np.zeros(len(t)), np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        data_t [dut.alpha] = alpha[i]
        data_t [dut.beta]  = beta[i]
        await Timer(1, 'ns')
        a[i] = data_t[dut.a]
        b[i] = data_t[dut.b]
        c[i] = data_t[dut.c]
    
    if plot_signals():

        # Plot inputs
        plt.subplot(2, 1, 1)
        plt.step(t, alpha, where='post')
        plt.step(t, beta, where='post')
        plt.title('Outputs')
        plt.legend(['alpha', 'beta'])
        
        # Plot outputs
        plt.subplot(2, 1, 2) 
        plt.step(t, a, where='post')
        plt.step(t, b, where='post')
        plt.step(t, c, where='post')
        plt.title('Outputs')
        plt.legend(['a', 'b', 'c'])

        plt.suptitle('Inverse Clarke Transform Test')
        plt.show()

if __name__ == '__main__': test_inv_clarke()