from vivado.tests.utils import *

def test_clarke(): run('clarke', 'math/transforms/clarke.sv')

@cocotb.test
async def clarke_tb(dut):
    
    # Get parameters
    fp = FixedPoint(4)

    # Define signals
    t = np.arange(0, 4*np.pi, 0.1)
    a, b = 3*np.cos(t), 3*np.cos(t-2*np.pi/3)
    alpha, beta = np.zeros(len(t)), np.zeros(len(t))

    # Dump signals
    for i in range(len(t)):
        dut.a.value = fp.to_signed(a[i])
        dut.b.value = fp.to_signed(b[i])
        await Timer(1, units='ns')
        alpha[i] = fp.from_signed(dut.alpha)
        beta[i] = fp.from_signed(dut.beta)
    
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