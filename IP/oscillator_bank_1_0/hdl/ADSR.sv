`timescale 1ns / 1ps

// Gated ADSR envelope generator.
//   - Rising edge of gate: (re)start attack from the current amplitude.
//   - Gate low during attack/decay/sustain: go straight to release.
//   - free pulses high for one cycle when release reaches zero and the FSM returns to idle.
//
// Amplitude is Q1.31 unsigned, limited to 0.0 .. 1.0 (32'h8000_0000).
// Step values are added/subtracted once per clock:
//   attack_step  = 1.0 / (t_attack / t_clk)
//   decay_step   = (1.0 - sustain) / (t_decay / t_clk)
//   release_step = sustain / (t_release / t_clk)
// Envelope output is unsigned Q0.16 (16'hFFFF ~= 1.0), same format as velocity gain.

logicparam logic [39:0] AMP_FLOOR = 1 << 29 // -60dB = 10^-3*2^39 <= 2^29

module adsr(
    input  logic        clk,
    input  logic        reset,
    input  logic        gate,
    input  logic [31:0] sustain_level,
    input logic [39:0] sum,
    output logic [39:0] amp,
    output common_pkg::state_t state,
    output logic [15:0] envelope,
    output logic        free
);
    localparam logic [31:0] MAX = 40'h80_0000_0000;

    state_t      state, state_next;
    logic [39:0] amp, amp_next;
    logic        gate_q;
    logic [39:0] sum;   // 33 bits so add/subtract can't wrap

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
                    else begin
                        if (sum >= MAX) begin
                            amp_next   = MAX;
                            state_next = DECAY;
                        end else
                            amp_next = sum[39:0];
                    end
                end

                DECAY: begin
                    if (!gate) state_next = RELEASE;
                    else begin
                        if (sum[32] || sum[39:0] <= sustain_level << 8) begin // Underflow or reached sustain
                            amp_next   = sustain_level << 8;
                            state_next = SUSTAIN;
                        end else
                            amp_next = sum[39:0];
                    end
                end

                SUSTAIN: begin
                    amp_next = sustain_level << 8;                   // Track live sustain changes
                    if (!gate) state_next = RELEASE;
                end

                RELEASE: begin
                    if (sum < AMP_FLOOR) begin
                        amp_next   = '0;
                        state_next = IDLE;
                        free       = 1'b1;
                    end
                end

                default: state_next = IDLE;
            endcase
        end
    end

    // Q1.31 (max 1.0) -> Q0.16, saturating 1.0 to 16'hFFFF
    assign envelope = amp[39] ? 16'hFFFF : amp[39:24];
endmodule
