import os
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
import struct

import cocotb
from cocotb.handle import HierarchyObject
from cocotb_tools.runner import Verilator
from cocotb.types import LogicArray
from cocotb.triggers import Timer, FallingEdge, RisingEdge
from cocotb.clock import Clock

BUILD_ARGS = [
    '--relative-includes',
    '--Wno-WIDTHTRUNC',
    '--Wno-ALWCOMBORDER',
    '--Wno-WIDTHEXPAND',
    '--Wno-UNOPTFLAT'
]

# ----------------------------------------------------------------------
# One-liners

bits = lambda handler: len(handler.value)
debug = lambda handler: handler._log.info(f'{handler._name} = {handler.value}')
uint = lambda handler: handler.value.to_unsigned()
sint = lambda handler: handler.value.to_signed()

# ----------------------------------------------------------------------
# Fixed point representation

class Fix: 
    def __init__(self, *args):
        if len(args)==3 and all(map(lambda x: isinstance(x, int), args)):
            self.sign, self.n_bits, self.f_bits = args
        elif len(args)==1 and isinstance(args[0], HierarchyObject):
            x = args[0]
            self.sign   = uint(x.S)
            self.n_bits = uint(x.N)
            self.f_bits = uint(x.F)
            x._log.info(
                f'type {x._name}::t = logic {"signed "*self.sign}'
                f'[{self.n_bits-1}:0], {self.f_bits} fractional bits '
            )
        else: raise ValueError('Invalid arguments')

    def debug(self, handler):
        handler._log.info(f'{handler._name} = {self.__getitem__(handler)}')

    def __setitem__(self, handler, real):
        value = int(real*(1<<self.f_bits))
        width = self.n_bits
        if self.sign: handler.value = LogicArray.from_signed(value, width)
        else:         handler.value = LogicArray.from_unsigned(value, width)

    def __getitem__(self, handler): 
        if self.sign: return sint(handler)/(1<<self.f_bits)
        else:         return uint(handler)/(1<<self.f_bits)


class Logic:
    def __init__(self, n_bits=1): self.n_bits = n_bits
    def __setitem__(self, handler, value):
        handler.value = LogicArray.from_unsigned(
            value=int(value), 
            width=self.n_bits
        )
    def __getitem__(self, handler): return uint(handler)


class Float32:
    def __setitem__(self, handler, value):
        handler.value = LogicArray.from_unsigned(
            value=struct.unpack('!I', struct.pack('!f', value))[0], 
            width=32
        )
    def __getitem__(self, handler):
        return struct.unpack('!f', handler.value)[0]


# ----------------------------------------------------------------------
# Decorators and other utilities

# def init_ff(test_function):

#     async def wrapper(dut):
#         await cocotb.start(Clock(dut.clk_i, 2, 'ns').start())
#         dut.nrst_i.value = 0
#         dut.en_i.value = 1
#         await Timer(2, 'ns')
#         dut.nrst_i.value = 1
#         await test_function(dut)

#     return wrapper

async def init_ff(dut):
    await cocotb.start(Clock(dut.clk_i, 2, 'ns').start())
    dut.nrst_i.value = 0
    dut.en_i.value = 1
    await Timer(2, 'ns')
    dut.nrst_i.value = 1

def get_src_files(dir):
    return [dir/Path(file) 
        for dir, _, dir_files in os.walk(dir) 
        for file in dir_files if file.endswith('.sv')
    ]


def plot_signals(): return True


# ----------------------------------------------------------------------
# Simulation runner

def run(
    top_module: str,
    files: str = '',
    parameters: dict = {},
    test_cases: list[str] = [],
    waves: bool = False
):
    # Move build dir to src/.../top_module/results
    root = Path(__file__).parent.parent
    build_dir = Path(__file__).parent/'__sim__'/top_module

    src_files = []

    if '.' in files:    # sources is a single file
        src_files.append(root/'rtl'/Path(files))
        test_dir = root/'rtl'/Path(files).parent
    else:               # sources is a directory
        src_files.extend(get_src_files(root/'rtl'/Path(files)))
        test_dir = root/'rtl'/Path(files)

    print(f'\nRunning test for "{top_module}" module...')
    print(f'Build dir: {build_dir}')
    print(f'Test dir: {test_dir}')
    print(f'Source list:')
    print('\n'.join(f'  - {file}' for file in src_files), '\n')

    sim = Verilator()
    sim.build(
        sources=src_files,
        hdl_toplevel=top_module,
        build_dir=build_dir,
        build_args=BUILD_ARGS,
        parameters=parameters,
        waves=waves
    )
    sim.test(
        hdl_toplevel=top_module,
        test_module=top_module+'_test',
        build_dir=build_dir,
        test_dir=build_dir,
        testcase=test_cases,
        waves=waves
    )
