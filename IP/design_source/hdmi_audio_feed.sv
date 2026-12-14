`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: hdmi_audio_feed
// Description: Turns the oscillator bank's 96 kHz samples into the 48 kHz sample
//              stream and sample clock that the hdl-util HDMI core sends as audio.
//
// The oscillator bank hands over a new sample in audio_hold each I2S frame
// (96.05 kHz) and toggles ack_toggle, the same handshake audio_interface uses.
// This module captures each sample in the I2S bit-clock domain, averages pairs of
// samples (a simple anti-alias filter before halving the rate) and outputs:
//   word      - 24-bit sample, changes on the falling edge of clk_audio
//   clk_audio - 48.03 kHz clock, rising edge mid-way through each word, which is
//               where the HDMI core samples word
//////////////////////////////////////////////////////////////////////////////////

module hdmi_audio_feed (
    input  logic               bck,          // I2S bit clock, 6.1475 MHz
    input  logic               reset,        // async, active high
    input  logic signed [31:0] sample,       // audio_hold: valid and stable after ack_toggle changes
    input  logic               ack_toggle,   // toggles when sample holds a new value

    output logic               clk_audio,    // 48.03 kHz sample clock for the HDMI core
    output logic signed [23:0] word          // sample for the HDMI core
);
    logic reset_bck;
    xpm_cdc_async_rst #(
        .DEST_SYNC_FF(4),
        .RST_ACTIVE_HIGH(1)
    ) reset_sync (
        .src_arst  (reset),
        .dest_clk  (bck),
        .dest_arst (reset_bck)
    );

    (* ASYNC_REG = "TRUE" *) logic [2:0] ack_sync;
    logic signed [31:0] sample_q;   // latest sample, captured from the 100 MHz domain
    logic signed [31:0] prev_q;     // the sample before it
    logic               phase;      // which half of the 48 kHz period we are in
    logic signed [32:0] pair_sum;

    assign pair_sum = sample_q + prev_q;

    always_ff @(posedge bck or posedge reset_bck) begin
        if (reset_bck) begin
            ack_sync  <= 3'b000;
            sample_q  <= '0;
            prev_q    <= '0;
            phase     <= 1'b0;
            clk_audio <= 1'b0;
            word      <= '0;
        end else begin
            ack_sync <= {ack_sync[1:0], ack_toggle};

            // A new 96 kHz sample has been handed over: sample is stable for several us
            if (ack_sync[2] ^ ack_sync[1]) begin
                sample_q <= sample;
                prev_q   <= sample_q;
                phase    <= ~phase;
                if (phase) begin
                    // Average of the last two samples; bits [32:9] of the sum are the top
                    // 24 bits of the 32-bit average.
                    word      <= pair_sum[32:9];
                    clk_audio <= 1'b0;
                end else begin
                    clk_audio <= 1'b1;   // word has been stable for one 96 kHz period
                end
            end
        end
    end
endmodule
