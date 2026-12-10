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

module adsr(
    input  logic        clk,
    input  logic        reset,
    input  logic        gate,
    input  logic [31:0] attack_step,
    input  logic [31:0] decay_step,
    input  logic [31:0] sustain_level,
    input  logic [31:0] release_step,
    output logic [15:0] envelope,
    output logic        free
);
    localparam logic [31:0] MAX = 32'h8000_0000;

    typedef enum logic [2:0] {IDLE, ATTACK, DECAY, SUSTAIN, RELEASE} state_t;

    state_t      state, state_next;
    logic [31:0] amp, amp_next;
    logic        gate_q;
    logic [32:0] sum;   // 33 bits so add/subtract can't wrap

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
        sum        = '0;

        if (gate && !gate_q) begin
            state_next = ATTACK;                        // (Re)trigger from current level
        end else begin
            case (state)
                IDLE: amp_next = '0;

                ATTACK: begin
                    if (!gate) state_next = RELEASE;
                    else begin
                        sum = amp + attack_step;
                        if (sum >= MAX) begin
                            amp_next   = MAX;
                            state_next = DECAY;
                        end else
                            amp_next = sum[31:0];
                    end
                end

                DECAY: begin
                    if (!gate) state_next = RELEASE;
                    else begin
                        sum = {1'b0, amp} - decay_step;
                        if (sum[32] || sum[31:0] <= sustain_level) begin // Underflow or reached sustain
                            amp_next   = sustain_level;
                            state_next = SUSTAIN;
                        end else
                            amp_next = sum[31:0];
                    end
                end

                SUSTAIN: begin
                    amp_next = sustain_level;                   // Track live sustain changes
                    if (!gate) state_next = RELEASE;
                end

                RELEASE: begin
                    if (amp > release_step)
                        amp_next = amp - release_step;
                    else begin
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
    assign envelope = amp[31] ? 16'hFFFF : amp[30:15];
endmodule
