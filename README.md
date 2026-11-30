# FPGA VGA Display Controller (Nexys A7-100T)

A VGA (Video Graphics Array) display controller written in Verilog for the Digilent Nexys A7-100T FPGA (Field-Programmable Gate Array) board. It generates a 640×480 @ 60 Hz video signal and draws a yellow square that bounces around a black screen. Built as a digital electronics subject project.

**Status:** synthesis, implementation and bitstream generation complete in Vivado 2025.2. Not yet tested on the physical board and monitor.

## How it works

A monitor draws an image line by line, left to right and top to bottom (raster scanning). The FPGA's job is to produce the timing signals that tell the monitor where each line and frame begins, and to output the colour for each pixel at exactly the right moment.

1. **Pixel clock.** A Clocking Wizard IP (Intellectual Property) core uses the chip's MMCM (Mixed-Mode Clock Manager) to turn the board's 100 MHz clock into a 25.175 MHz pixel clock. A register-toggled clock divider was tried first, but it caused hold-time violations, so the dedicated clock hardware is used instead.
2. **Counters.** A horizontal counter (0–799) and a vertical counter (0–524) track the current pixel position, including the blanking regions.
3. **Sync signals.** HSYNC and VSYNC (horizontal and vertical synchronization) are active-low pulses generated from the counter values.
4. **Visible area.** Colour is only driven while the counters are inside the 640×480 visible region; elsewhere the output is black.
5. **Moving square.** Once per frame (60 times per second) the square moves `SPEED` pixels and reverses direction when it reaches a screen edge.
6. **RGB (Red, Green, Blue) output.** The square is yellow (red and green at full intensity, blue off).

### 640×480 @ 60 Hz timing

| | Visible | Front porch | Sync pulse | Back porch | Total |
|---|---|---|---|---|---|
| Horizontal (pixels) | 640 | 16 | 96 | 48 | 800 |
| Vertical (lines) | 480 | 10 | 2 | 33 | 525 |

## Repository layout

```
src/vga_controller.v             Verilog design (top module)
constraints/vga_constraints.xdc  Pin assignments (XDC: Xilinx Design Constraints)
```

## Hardware and software required

- Digilent Nexys A7-100T board (part `xc7a100tcsg324-1`)
- Monitor with a VGA input, or an active VGA-to-HDMI adapter, plus a VGA cable
- USB cable for programming the board
- Vivado ML Standard (free edition), with Artix-7 support and the Digilent board files installed

## Build steps

1. In Vivado, create an RTL project and select the **Nexys A7-100T** board.
2. Create the Clocking Wizard IP: IP Catalog → *Clocking Wizard*. Name it `clk_wiz_0`, set the primary input clock to **100 MHz**, enable only `clk_out1`, and request **25.175 MHz** (Vivado reports 25.17301 MHz actual). Leave everything else at default and generate the output products.
3. Add `src/vga_controller.v` as a design source.
4. Add `constraints/vga_constraints.xdc` as the constraints file. Make sure it is the only constraints file in the project.
5. Run Synthesis, then Implementation, then Generate Bitstream.
6. Open Hardware Manager, auto-connect to the board and program the device.
7. Connect the VGA cable. A yellow square should bounce around a black screen. The centre button (BTNC) resets the design.

## Customising

- **Colour:** edit the three `assign` lines under *Step 6* in `vga_controller.v`. Each channel is 4 bits (`4'h0` to `4'hF`).
- **Speed:** change `localparam SPEED` (pixels per frame; `1` is the slowest whole-pixel speed).
- **Size:** change `localparam SQ_SIZE`.

## Pin assignments

Taken from Digilent's official `Nexys-A7-100T-Master.xdc`. Basys 3 pin numbers do not work on this board.

| Signal | Pins |
|---|---|
| `clk100MHz` | E3 |
| `reset` (BTNC) | N17 |
| `vgaRed[3:0]` | A4, C5, B4, A3 |
| `vgaGreen[3:0]` | A6, B6, A5, C6 |
| `vgaBlue[3:0]` | D8, D7, C7, B7 |
| `hsync`, `vsync` | B11, B12 |

## Troubleshooting notes

- **Hold-time critical warning:** caused by generating the pixel clock with an ordinary register divider. Use the Clocking Wizard.
- **`'XXX' is not a valid site or package pin name`:** a pin in the XDC does not exist on this package. Re-check against the official master XDC.
- **DRC (Design Rule Check) `UCIO-1` / `NSTD-1`:** some ports have no pin location or I/O standard. Make sure the XDC is complete and is the only constraints file in the project.
- **Stale results after changing constraints:** reset both `synth_1` and `impl_1` runs and rebuild from Run Synthesis.
