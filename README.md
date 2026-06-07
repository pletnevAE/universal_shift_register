# Universal Shift Register
A parameterizable Universal Shift Register implemented in Verilog with verification using SystemVerilog Testbench.

Clone the Repo:
```
git clone https://github.com/pletnevAE/Universal_Shift_Register.git
```

## Overview
The module is designed to perform operations of parallel data loading, state storage, and sequential data shifting both left and right.

Typical applications:
+ SIPO (Serial-In, Parallel-Out), PISO (Parallel-In, Serial-Out);
+ Hardware basis of communication protocols (SPI, UART);
+ I/O Expanders;
+ Pipelining.

## Architecture
The architecture of the universal shift register is based on a classical synchronous circuit with controlled multiplexing of the inputs of each trigger. Key implementation features:
+ Register size parameterization;
+ Asynchronous Active-Low reset (`rst_n`) is used;
+ The direction of the shift is selected using the `dir` input;
+ Hard-coded control priorities (Reset $\rightarrow$ Parallel Load $\rightarrow$ Shift $\rightarrow$ Storage).

![alt text](img/RTL.png)

## Interface
### Parameters:
| Parameter | Default Value | Description |
|:--:|:--:|:--:|
| `WIDTH` | 8 | Input and output data width |

### Signals:
| Port | Direction | Width | Description |
|:--:|:--:|:--:|:--:|
| `clk` | Input | 1 | Clock Signal |
| `rst_n` | Input | 1 | Asynchronous Active-Low Reset |
| `dir` | Input | 1 | Shift direction signal (`0` - shift left, `1` - shift right) |
| `en` | Input | 1 | Input strobe signal |
| `load` | Input | 1 | Parallel input data register load signal |
| `s_in_l` | Input | 1 | Serial input for left shift |
| `s_in_r` | Input | 1 | Serial input for right shift |
| `data_in` | Input | `WIDTH` | Parallel input |
| `data_out` | Output | `WIDTH` | Parallel output |
| `s_out_l` | Output | 1 | Serial output, MSB |
| `s_out_r` | Output | 1 | Serial output, LSB |

## Utilization
The project was synthesized for the 10M50DAF484C6GES FPGA on the DE10-Lite board using Quartus 22.1 Standard Edition.

For `WIDTH = 8`, without additional optimization modes, the following results were obtained:
| FPGA | LUT | FF |
|:--:|:--:|:--:|
| 10M50DAF484C6GES | 10 | 8 |

## Simulation
Simulation was performed in ModelSim 10.6d. The **testbench.sv** file is self-checking and performs 5 tests: 
1) Parallel loading; 
2) Shift left; 
3) Shift right; 
4) Priority checking; 
5) Random stimulus.

The clock signal frequency is set by the `CLK_PERIOD` parameter. The number of cycles of the active reset signal is set by the `RESET_CYCLES` parameter. The number of random stimulus cycles is specified by the `RAND_CYCLES` parameter.

If errors are detected, the testbench prints the total number of errors at the end of simulation.

In case of successful verification, the following message is displayed in the console:
```
[PASS] UNIVERSAL SHIFT REGISTER MODULE TESTS PASSED!
```
Waveforms window:
![alt text](img/waveforms1.png)
![alt text](img/waveforms2.png)