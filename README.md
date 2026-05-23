# Microprocessor Project

This project implements a custom 32-bit RISC-like processor designed with Verilog.

## Processor Specifications
- **Architecture:** Custom 32-bit RISC-like.
- **Registers:** 16 general-purpose registers (R0-R15).
- **Instruction Set:** Supports various arithmetic, logical, memory, and control flow instructions, including:
  - Arithmetic: `ADD`, `SUB`, `MUL`
  - Logical: `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SLT`
  - Immediate: `ADDI`, `ANDI`, `ORI`, `LUI`
  - Memory: `LW`, `SW`
  - Control Flow: `BEQ`, `BNE`, `J`, `JAL`, `JR`, `CALL`, `RET`, `NOP`, `HALT`

## Technical Documentation
For a detailed architectural breakdown including the State Machine (MdE), Datapath, and Control Signals, please refer to the [MdE, Datapath, MdED.pdf](MdE,%20Datapath,%20MdED.pdf) file.

## Creating a New Assembly Program
To create a new `programa.hex` from an assembly file (`.asm`):

1.  Navigate to the `gerar_assembly` directory.
2.  Edit or create an `.asm` file (e.g., `my_program.asm`).
3.  Run the assembler script:
    ```bash
    python3 assembler.py my_program.asm
    ```
4.  The assembler will generate `programa.hex` in the same directory. Ensure this file is accessible by the processor's instruction memory (`memprog.v`).

*Note: You can change the output file name by modifying the `output_hex` variable in `gerar_assembly/assembler.py`.*

## Waveform Simulation with Icarus Verilog and GTKWave

### Prerequisites: Installation
Before running simulations, ensure you have `iverilog` and `gtkwave` installed:

- **Ubuntu/Debian:**
  ```bash
  sudo apt update
  sudo apt install iverilog gtkwave
  ```
- **Fedora:**
  ```bash
  sudo dnf install iverilog gtkwave
  ```
- **Arch Linux:**
  ```bash
  sudo pacman -S iverilog gtkwave
  ```

### Running Simulation
To simulate the processor and view the waveforms:

1.  **Compile the design and testbench:**
    ```bash
    iverilog -o tb_microtop.vvp tb_microtop.v microtop.v microprocessador.v datapath.v alu.v memprog.v memdata.v components/alu/*.v components/mux/*.v components/reg/*.v
    ```
    *(Note: Ensure all necessary source files are included based on your specific module structure).*

2.  **Run the simulation:**
    ```bash
    vvp tb_microtop.vvp
    ```
    This will generate the `ondas_microtop_final.vcd` file.

3.  **View waveforms:**
    ```bash
    gtkwave ondas_microtop_final.vcd
    ```
    You can use the saved `sim.gtkw` file to load predefined signal configurations for better visualization:
    ```bash
    gtkwave ondas_microtop_final.vcd --save=sim.gtkw
    ```
    ![GTKWave Simulation View](gtkwave.png)

### Customizing Configuration
- **VCD File Name:** Change the filename inside `tb_microtop.v` at the `$dumpfile` command.
- **Memory File Name:** Change the `HEX_FILE` parameter value in `memprog.v` or override it during instantiation.

## Project Strengths
- **Custom Design:** A fully functional, custom 32-bit processor architecture.
- **Structured Development:** Clear separation between controller, datapath, and components.
- **Automated Assembler:** Includes a Python-based assembler, simplifying the process of creating and testing new programs.
- **Robust Simulation:** Provided testbench (`tb_microtop.v`) enables detailed verification through both console monitoring and VCD file generation for visual analysis.
