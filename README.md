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

**Note:** Packet metadata is internally generated for demonstration. Live Ethernet packet reception and parsing are not implemented.
