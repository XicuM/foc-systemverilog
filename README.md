# FOC-SystemVerilog

This repository contains the source code for a self-made inverter firmware, designed to control an Interior Permanent Magnet Synchronous Motor (IPMSM) using Field-Oriented Control (FOC) with Space Vector Pulse Width Modulation (SVPWM). The project is implemented in Python and SystemVerilog. This project includes support for Xilinx Zynq-based FPGA.


## Guidelines

### Building the project

[SCons](https://scons.org/) is used to build the project. The build system is configured in the `SConstruct` file located in the root directory. 

```bash
scons
```

### Running unit tests

Unit tests are written using [cocotb](https://cocotb.readthedocs.io/en/stable/). To run the tests, you need to have a simulator installed (e.g., [Verilator](https://verilator.org/) or [Xilinx Vivado](https://www.xilinx.com/products/design-tools/vivado.html)). The tests can be run using the following command:

```bash
pytest
```

You can select which test to run by specifying the path to the test file. The `pytest` extension in VSCode can be used to run selected tests as well, directly from the editor.


## Planning

1. Planning
   1. Requirements
      - [ ] Search tool for tracking requirements
      - [ ] Define requirements
   2. Work Breakdown Structure
      - [ ] Search tool for tracking WBS
      - [ ] Define WBS
2. Design
   1. Control Architecture
      - [ ] Investigate control strategies
   2. General System Architecture
      - [ ] Document general system architecture
3. Implementation
   1. Unit tests
      - [ ] Torque Control
      - [ ] Speed Control
      - [ ] Current Control
      - [ ] Decoupling
   2. Hardware implementation
      - [ ] AXI interface
      - [ ] Processing System
   3. Software
      - [ ] Investigate State Machine implementations

## Developer notes

- [ ] Investigate how to implement two modules in the same testfile in cocotb -> Not worth it
- [ ] Search for noise of Zynq ADCs
- [ ] Change plot configuration
- [ ] HW Resource optimization
   - [ ] Cordic: sequential
   - [ ] Park and inv. park can share the same cordic hardware
- [ ] Why not MTPV? Because the infinite speed point is outside the current limit circle
- [ ] Scripts on scripts folder
- [ ] Check that speed electric and mechanical conversion are integrated!
- [ ] Add demagnetization limit: id_L = - ε_L * λ_m / L_d
- [ ] Plot currents for characterization of the motor
- [ ] Change plt.show() to plt.savefig() to avoid blocking the execution (or use --plot option)