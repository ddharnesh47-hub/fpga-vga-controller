// ----------------------------------------------------------------------
// VGA (Video Graphics Array) display controller
// Board  : Digilent Nexys A7-100T (xc7a100tcsg324-1)
// Output : 640x480 @ 60 Hz, a yellow square bouncing around a black screen
//
// Requires the Clocking Wizard IP "clk_wiz_0" (100 MHz in, 25.175 MHz out).
// See README.md for the exact settings.
// ----------------------------------------------------------------------
module vga_controller(
    input wire clk100MHz,
    input wire reset,
    output wire hsync,
    output wire vsync,
    output wire [3:0] vgaRed,
    output wire [3:0] vgaGreen,
    output wire [3:0] vgaBlue
);

    // ------------------------------------------------------
    // Step 1: Generate the pixel clock from the 100 MHz input
    // using the Clocking Wizard IP (dedicated clock hardware)
    // ------------------------------------------------------
    wire pixel_clk;
    wire clk_locked;

    clk_wiz_0 clk_gen (
        .clk_out1 (pixel_clk),
        .reset    (reset),
        .locked   (clk_locked),
        .clk_in1  (clk100MHz)
    );

    // ------------------------------------------------------
    // Step 2: VGA 640x480 @ 60Hz timing constants
    // ------------------------------------------------------
    localparam H_VISIBLE     = 640;
    localparam H_FRONT_PORCH = 16;
    localparam H_SYNC_PULSE  = 96;
    localparam H_BACK_PORCH  = 48;
    localparam H_TOTAL       = 800;

    localparam V_VISIBLE     = 480;
    localparam V_FRONT_PORCH = 10;
    localparam V_SYNC_PULSE  = 2;
    localparam V_BACK_PORCH  = 33;
    localparam V_TOTAL       = 525;

    reg [9:0] h_count = 0;
    reg [9:0] v_count = 0;

    always @(posedge pixel_clk) begin
        if (reset) begin
            h_count <= 0;
            v_count <= 0;
        end else begin
            if (h_count == H_TOTAL - 1) begin
                h_count <= 0;
                if (v_count == V_TOTAL - 1)
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
            end else begin
                h_count <= h_count + 1;
            end
        end
    end

    // ------------------------------------------------------
    // Step 3: Generate sync pulses (active LOW)
    // ------------------------------------------------------
    assign hsync = ~((h_count >= (H_VISIBLE + H_FRONT_PORCH)) &&
                      (h_count <  (H_VISIBLE + H_FRONT_PORCH + H_SYNC_PULSE)));

    assign vsync = ~((v_count >= (V_VISIBLE + V_FRONT_PORCH)) &&
                      (v_count <  (V_VISIBLE + V_FRONT_PORCH + V_SYNC_PULSE)));

    // ------------------------------------------------------
    // Step 4: Determine visible display area
    // ------------------------------------------------------
    wire video_active;
    assign video_active = (h_count < H_VISIBLE) && (v_count < V_VISIBLE);

    // ------------------------------------------------------
    // Step 5: Moving square logic
    // ------------------------------------------------------
    reg [9:0] sq_x = 100;
    reg [9:0] sq_y = 100;
    reg dir_x = 1;   // 1 = moving right, 0 = moving left
    reg dir_y = 1;   // 1 = moving down,  0 = moving up
    localparam SQ_SIZE = 40;
    localparam SPEED = 2;   // pixels moved per frame (60 frames per second)

    wire frame_tick = (v_count == V_VISIBLE) && (h_count == 0); // once per frame

    always @(posedge pixel_clk) begin
        if (frame_tick) begin
            // Move horizontally
            if (dir_x)
                sq_x <= sq_x + SPEED;
            else
                sq_x <= sq_x - SPEED;

            if (sq_x >= (H_VISIBLE - SQ_SIZE - SPEED))
                dir_x <= 0;
            else if (sq_x <= SPEED)
                dir_x <= 1;

            // Move vertically
            if (dir_y)
                sq_y <= sq_y + SPEED;
            else
                sq_y <= sq_y - SPEED;

            if (sq_y >= (V_VISIBLE - SQ_SIZE - SPEED))
                dir_y <= 0;
            else if (sq_y <= SPEED)
                dir_y <= 1;
        end
    end

    wire square_on;
    assign square_on = (h_count >= sq_x) && (h_count < sq_x + SQ_SIZE) &&
                        (v_count >= sq_y) && (v_count < sq_y + SQ_SIZE);

    // ------------------------------------------------------
    // Step 6: RGB (Red, Green, Blue) output logic
    // Yellow = full red + full green + no blue
    // ------------------------------------------------------
    assign vgaRed   = (video_active && square_on) ? 4'hF : 4'h0;
    assign vgaGreen = (video_active && square_on) ? 4'hF : 4'h0;
    assign vgaBlue  = 4'h0;

endmodule
