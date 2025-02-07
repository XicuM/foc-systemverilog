from vivado.tests.utils import *

def test_inv_clarke(): run('inv_clarke', 'math/transforms/inv_clarke.sv')

@cocotb.test
async def inv_clarke_tb(dut):

# Get parameters
    fp = FixedPoint(8)

    # Define signals
    t = np.arange(0, 4*np.pi, 0.1)
    alpha, beta = np.cos(t), np.sin(t)
    a, b, c = np.zeros(len(t)), np.zeros(len(t)), np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        dut.alpha.value = fp.to_signed(alpha[i])
        dut.beta.value = fp.to_signed(beta[i])
        await Timer(1, units='ns')
        a[i] = fp.from_signed(dut.a)
        b[i] = fp.from_signed(dut.b)
        c[i] = fp.from_signed(dut.c)
    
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