from vivado.tests.utils import *

def test_division(): run('division', 'math')

@cocotb.test
async def division_tb(dut):
    fp = FixedPoint(5)
    
    # Define signals
    dividend = [6.0, 2.0]
    divisor = [6.0, 0.25]

    # Perform divisions
    for i in range(len(dividend)):
        dut.dividend = fp.to_unsigned(dividend[i])
        dut.divisor  = fp.to_unsigned(divisor[i])
        await Timer(2, units='ns')
        dut._log.info(f"{i}: {dividend[i]} / {divisor[i]} = {fp.from_unsigned(dut.quotient)}")
        dut._log.info(f"   {dut.dividend.value} / {dut.divisor.value} = {dut.quotient.value}")
        dut._log.info(f"   {dividend[i]} % {divisor[i]} = {fp.from_unsigned(dut.remainder)}")
        dut._log.info(f"   {dut.dividend.value} % {dut.divisor.value} = {dut.remainder.value}")

    assert False