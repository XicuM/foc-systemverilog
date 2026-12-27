import sys, os
sys.path.append(os.getcwd())
from tests.utils import *


def float_to_fixed_test(): run('float_to_fixed', 'math/float')


@cocotb.test
async def float_to_fixed_tb(dut):
    input_float = 314.2346
    input_fixed = LogicArray.from_signed(
        value=int(input_float*(1<<uint(dut.F_BITS))), 
        width=uint(dut.N_BITS)
    )
    type_t = Fix(1, uint(dut.N_BITS), uint(dut.F_BITS))
    print(list(filter(lambda x: x[0]!='_', dir(dut))))
    dut.float_i.value = float_to_bin(input_float)
    await Timer(1, 'ns')
    print_fixed = lambda x: str(bin(uint(x))[2:]).zfill(uint(dut.N_BITS))
    dut.float_i._log.info(f'  Input real: {input_float}')
    dut.float_i._log.info(f' Input fixed: {input_fixed}')
    dut.fixed_o._log.info(f' Output real: {type_t[dut.fixed_o]}') 
    dut.fixed_o._log.info(f'Output fixed: {print_fixed(dut.fixed_o)}')
    dut.mantissa._log.info(f'    Mantissa: {uint(dut.mantissa):024b}')
    dut.fixed_value._log.info(f' Fixed value: {print_fixed(dut.fixed_value)}')
    dut.scale_factor._log.info(f'    Exponent: {uint(dut.scale_factor)}')


if __name__ == "__main__": float_to_fixed_test()