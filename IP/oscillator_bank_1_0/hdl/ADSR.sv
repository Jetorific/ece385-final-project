`timescale 1ns / 1ps

// Shared types. Declared here because ADSR.sv is the first SystemVerilog file in
// component.xml's compile order, so the package exists before any module uses it.
package common_pkg;

    typedef enum logic [2:0] {IDLE, ATTACK, DECAY, SUSTAIN, RELEASE} state_t;

endpackage


// Gated ADSR envelope generator.
//   - Rising edge of gate: (re)start attack from the current amplitude.
//   - Gate low during attack/decay/sustain: go straight to release.
//   - free pulses high for one cycle when release falls below -60 dB and the FSM returns to idle.
//
// Amplitude is Q1.39 unsigned, limited to 0.0 .. 1.0 (40'h80_0000_0000).
// The next amplitude (sum) is computed outside this module in the shared, time-multiplexed
// pipeline in oscillator_bank_v1_0.sv, one voice per clock, so each voice gets a new sum
// every NUM_OSCILLATORS clocks:
//   ATTACK:          sum = amp + attack_step                 (linear rise)
//   DECAY / RELEASE: sum = amp - amp * m * 2^-s              (exponential fall, linear in dB)
// Envelope output is unsigned Q0.16 (16'hFFFF ~= 1.0), same format as velocity gain.

module adsr
    import common_pkg::*;
(
    input  logic        clk,
    input  logic        reset,
    input  logic        gate,
    input  logic [31:0] sustain_level,  // Q1.31, shifted up to Q1.39 internally
    input  logic [39:0] sum,            // Next amplitude from the shared pipeline
    input  logic        sum_fresh,     // Sum was computed for the current state
    output logic [39:0] amp,
    output state_t      state,
    output logic [15:0] envelope,
    output logic        free
);
    localparam logic [39:0] MAX       = 40'h80_0000_0000;
    localparam logic [39:0] AMP_FLOOR = 40'd1 << 23;   // CHANGED: -96 dB, envelope[15:0] reaches 0 here

    state_t      state_next;
    logic [39:0] amp_next;
    logic        gate_q;
    logic [39:0] sustain_amp;

    assign sustain_amp = {sustain_level, 8'b0};          // Q1.31 -> Q1.39

    always_ff @(posedge clk) begin
        if (reset) begin
            state  <= IDLE;
            amp    <= '0;
            gate_q <= 1'b0;
        end else begin
            state  <= state_next;
            amp    <= amp_next;
            gate_q <= gate;
        end
    end

    always_comb begin
        state_next = state;
        amp_next   = amp;
        free       = 1'b0;

        if (gate && !gate_q) begin
            state_next = ATTACK;                        // (Re)trigger from current level
        end else begin
            case (state)
                IDLE: amp_next = '0;

                ATTACK: begin
                    if (!gate) state_next = RELEASE;
                    else if (sum_fresh) begin
                        if (sum >= MAX) begin
                            amp_next   = MAX;
                            state_next = DECAY;
                        end else
                            amp_next = sum;
                    end
                end

                DECAY: begin
                    // amp - amp*c can't underflow, so no underflow check is needed.
                    // With sustain = 0 the decay never reaches SUSTAIN: once amp is around -114 dB
                    // the decrement (amp[39:16] * m >> (s-16)) truncates to 0 and amp stops falling.
                    // That is inaudible, and gate-off still moves to RELEASE, which frees the voice.
                    if (!gate) state_next = RELEASE;
                    else if (sum_fresh) begin
                        if (sum <= sustain_amp) begin   // Reached sustain
                            amp_next   = sustain_amp;
                            state_next = SUSTAIN;
                        end else
                            amp_next = sum;
                    end
                end

                SUSTAIN: begin
                    amp_next = sustain_amp;             // Track live sustain changes
                    if (!gate) state_next = RELEASE;
                end

                RELEASE: begin
                    if (sum_fresh) begin
                        if (sum < AMP_FLOOR) begin          // Below -60 dB: done
                            amp_next   = '0;
                            state_next = IDLE;
                            free       = 1'b1;
                        end else
                            amp_next = sum;
                    end
                end

                default: state_next = IDLE;
            endcase
        end
    end

    // Q1.39 (max 1.0) -> Q0.16, saturating 1.0 to 16'hFFFF
    assign envelope = amp[39] ? 16'hFFFF : amp[38:23];
endmodule
