`timescale 1ns / 1ps

module top(
    input  logic        clk,        // 100MHz on Basys3
    input  logic        btnC,       // Center button for reset
    input  logic [7:0]  sw,         // Switches for color input
    output logic        Hsync,      // VGA Horizontal Sync
    output logic        Vsync,      // VGA Vertical Sync
    output logic [3:0]  vgaRed,     // VGA Red (4-bit)
    output logic [3:0]  vgaGreen,   // VGA Green (4-bit)
    output logic [3:0]  vgaBlue     // VGA Blue (4-bit)
    );

    // ------------------------------------------------------------------
    // 1. Clock Divider: Generate 25 MHz from 100 MHz
    // ------------------------------------------------------------------
    logic [1:0] clock_counter;
    logic       clk_25mhz;

    always_ff @(posedge clk) begin
        clock_counter <= clock_counter + 1;
    end

    // Bit 1 toggles every 4th cycle of 100MHz (100 / 4 = 25 MHz)
    assign clk_25mhz = clock_counter[1];

    // ------------------------------------------------------------------
    // 2. Reset Synchronizer (Shift Register)
    // ------------------------------------------------------------------
    // This creates a stable reset signal aligned to the clock
    // to prevent metastability when you press the button.
    logic [3:0] reset_sr = 0;
    logic       reset_clean;

    always_ff @(posedge clk) begin
        // Shift left, pull in button state at LSB
        reset_sr <= {reset_sr[2:0], btnC};
    end

    assign reset_clean = reset_sr[3];

    // ------------------------------------------------------------------
    // 3. VGA Module Instantiation
    // ------------------------------------------------------------------
    // Internal wires to catch the counter outputs (even if not outputting to pins)
    logic [9:0] hc_internal;
    logic [9:0] vc_internal;

    vga vga_instance (
        .vgaclk(clk_25mhz),
        .rst(reset_clean),
        
        // Mapping Switches to Color Inputs
        // Red gets 3 bits (switches 7, 6, 5)
        .input_red(sw[7:5]),
        // Green gets 3 bits (switches 4, 3, 2)
        .input_green(sw[4:2]),
        // Blue gets 2 bits (switches 1, 0)
        .input_blue(sw[1:0]),

        // Coordinate outputs (unused in top level, but connected)
        .hc_out(hc_internal),
        .vc_out(vc_internal),

        // VGA Physical Outputs
        .hsync(Hsync),
        .vsync(Vsync),
        .red(vgaRed),
        .green(vgaGreen),
        .blue(vgaBlue)
    );

endmodule