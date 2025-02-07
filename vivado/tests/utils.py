import os
import yaml
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt

import cocotb
from cocotb.runner import get_runner
from cocotb.triggers import Timer, FallingEdge, RisingEdge
from cocotb.clock import Clock


# Define fixed point class
class FixedPoint:
    def __init__(self, f_bits):
        self.f_bits = f_bits
    def to_unsigned(self, x):
        return int(x*(1<<self.f_bits))
    def to_signed(self, x):
        return int(x*(1<<self.f_bits))
    def from_unsigned(self, x):
        return x.value.integer/(1<<self.f_bits)
    def from_signed(self, x):
        return x.value.signed_integer/(1<<self.f_bits)


# Load simulation settings
with open(Path(__file__).parent/'sim_config.yaml', 'r') as f:
    settings = yaml.load(f, Loader=yaml.FullLoader)


def plot_signals():
    settings_path = Path(__file__).parent/'sim_config.yaml'
    if os.path.exists(settings_path):
        with open(settings_path, 'r') as f:
            return yaml.safe_load(f)['plot']
    else: return False


def init_ff(test_function):

    async def wrapper(dut):
        await cocotb.start(Clock(dut.clk_i, 2, units='ns').start())
        dut.nrst_i.value = 0
        dut.en_i.value = 1
        await Timer(2, units='ns')
        dut.nrst_i.value = 1
        await test_function(dut)

    return wrapper


def get_src_files(dir):
    src_files = []
    for dir, _, dir_files in os.walk(dir):
        for file in dir_files:
            if file.endswith('.sv'):
                src_files.append(dir/Path(file))
    return src_files


def run(
    top_module: str,
    files: str = '',
    parameters: dict = {},
    test_cases: list[str] = [],
    waves: bool = False
):
    root = Path(__file__).parent.parent
    build_dir = Path(__file__).parent/'__sim__'/top_module

    src_files = []
    src_files.append(root/'src'/'include.svh')
    
    # sources is a single file
    if '.' in files: 
        src_files.append(root/'src'/Path(files))
        test_dir = root/'src'/Path(files).parent
    # sources is a directory
    else:
        src_files.extend(get_src_files(root/'src'/Path(files)))
        test_dir = root/'src'/Path(files)

    print(f'\nRunning test for "{top_module}" module...')
    print(f'Build dir: {build_dir}')
    print(f'Test dir: {test_dir}')
    print(f'Source files:')
    print('\n'.join(f'  - {file}' for file in src_files), '\n')

    runner = get_runner(os.getenv('SIM', settings['sim']))
    runner.build(
        sources=src_files,
        hdl_toplevel=top_module,
        build_dir=build_dir,
        build_args=settings['build_args'],
        parameters=parameters,
        waves=waves
    )
    runner.test(
        hdl_toplevel=top_module,
        test_module=top_module+'_test',
        build_dir=build_dir,
        test_dir=build_dir,
        testcase=test_cases,
        waves=waves
    )