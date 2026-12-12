# Hardware-Based IIoT Firewall Using Verilog HDL

A prototype hardware-based firewall designed using Verilog HDL and implemented on the Digilent Nexys 4 Artix-7 FPGA board.

### Features
- TCP and UDP packet filtering
- Source and destination IP verification
- Destination port checking
- Default-deny security policy
- Allowed and dropped packet counters
- Rejection alarm and LED status indication

### Tools & Technologies
- Verilog HDL
- AMD/Xilinx Vivado 2023.1
- Artix-7 FPGA (XC7A100T)
- Digilent Nexys 4

### Implementation
The design uses combinational rule matching and sequential decision logic to process packet metadata.

## FPGA Implementation Results

The design was implemented using AMD/Xilinx Vivado 2023.1 on the Artix-7 XC7A100T FPGA.

| Parameter | Result |
|---|---:|
| Clock Frequency | 100 MHz |
| Slice LUTs | 23 |
| Flip-Flops | 50 |
| LUT Utilization | 0.04% |
| FF Utilization | 0.04% |
| Worst Negative Slack (WNS) | +5.973 ns |
| Hold Slack (WHS) | +0.190 ns |
| Estimated Total On-Chip Power | 0.098 W |
| Estimated Dynamic Power | 0.001 W |

### Simulation Results

- Total checks: 8
- Passed checks: 8
- Failed checks: 0
- Allowed packets: 2
- Dropped packets: 5

### Timing Analysis

Vivado timing analysis reported positive setup and hold slack, with zero failing endpoints for both checks. All user-specified timing constraints were met.

**Note:** Power values are tool estimates with medium confidence, not physical measurements.
