## Xilinx Design Constraints for the Digilent Nexys A7-100T (xc7a100tcsg324-1)

## Clock signal (100 MHz)
set_property PACKAGE_PIN E3 [get_ports clk100MHz]
set_property IOSTANDARD LVCMOS33 [get_ports clk100MHz]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk100MHz]

## Reset button (BTNC - center push button)
set_property PACKAGE_PIN N17 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## VGA Connector (from Digilent's official Nexys-A7-100T-Master.xdc)
set_property PACKAGE_PIN A3 [get_ports {vgaRed[0]}]
set_property PACKAGE_PIN B4 [get_ports {vgaRed[1]}]
set_property PACKAGE_PIN C5 [get_ports {vgaRed[2]}]
set_property PACKAGE_PIN A4 [get_ports {vgaRed[3]}]

set_property PACKAGE_PIN C6 [get_ports {vgaGreen[0]}]
set_property PACKAGE_PIN A5 [get_ports {vgaGreen[1]}]
set_property PACKAGE_PIN B6 [get_ports {vgaGreen[2]}]
set_property PACKAGE_PIN A6 [get_ports {vgaGreen[3]}]

set_property PACKAGE_PIN B7 [get_ports {vgaBlue[0]}]
set_property PACKAGE_PIN C7 [get_ports {vgaBlue[1]}]
set_property PACKAGE_PIN D7 [get_ports {vgaBlue[2]}]
set_property PACKAGE_PIN D8 [get_ports {vgaBlue[3]}]

set_property PACKAGE_PIN B11 [get_ports hsync]
set_property PACKAGE_PIN B12 [get_ports vsync]

set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports hsync]
set_property IOSTANDARD LVCMOS33 [get_ports vsync]
