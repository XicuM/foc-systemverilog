import sys, os
sys.path.append(os.getcwd())
from tests.utils import *


def fixed_to_float_test(): run('fixed_to_float', 'math/float')


@cocotb.test
async def fixed_to_float_tb(dut):
    input_float = 314.159
    type_t = Fix(1, uint(dut.N_BITS), uint(dut.F_BITS))
    type_t[dut.fixed_i] = input_float
    await Timer(1, 'ns')
    dut.fixed_i._log.info(f'  Input real: {input_float}')
    dut.fixed_i._log.info(f' Input float: {float_to_bin(input_float):032b}')
    dut.float_o._log.info(f' Output real: {to_float(dut.float_o)}') 
    dut.float_o._log.info(f'Output float: {uint(dut.float_o):032b}') 


if __name__ == "__main__": fixed_to_float_test()