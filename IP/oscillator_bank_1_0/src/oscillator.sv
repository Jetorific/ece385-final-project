module oscillator(
    input  logic Clk,
    input  logic reset,
    input  logic [23:0] count_increment,
    input  logic signed [15:0] sample,
    input  logic [15:0] gain,               // Unsigned Q0.16 linear gain (0xFFFF ~= unity), see velocity_gain_128x16.mem

    // ADSR
    input  logic gate,                      // High while the note is held
    input  logic [31:0] attack_step,
    input  logic [31:0] decay_step,
    input  logic [31:0] sustain_level,
    input  logic [31:0] release_step,

    output logic signed [31:0] audio_sig,   // sample * gain * envelope, full scale at 2^31
    output logic [31:0] counter,
    output logic free                       // One-cycle pulse when release finishes
);
    logic [15:0] envelope;
    logic [31:0] gain_env;                  // gain * envelope, Q0.32
    logic [15:0] gain_env_q;
    logic signed [32:0] scaled_sample;

    adsr u_adsr (
        .clk           (Clk),
        .reset         (reset),
        .gate          (gate),
        .attack_step   (attack_step),
        .decay_step    (decay_step),
        .sustain_level (sustain_level),
        .release_step  (release_step),
        .envelope      (envelope),
        .free          (free)
    );

    // Update phase
    always_ff @(posedge Clk) begin
        if (reset)
            counter <= 32'b0;
        else
            counter <= counter + count_increment;
    end

    // Stage 1: combine velocity gain and envelope (unsigned Q0.16 * Q0.16 -> Q0.16)
    assign gain_env = gain * envelope;

    // Stage 2: 17x17 signed multiply, gain_env gets a zero sign bit so it stays positive.
    // |sample * gain_env| < 2^15 * 2^16 = 2^31, so the product always fits in 32 signed bits.
    assign scaled_sample = sample * $signed({1'b0, gain_env_q});

    // Pipelining DSP operations
    always_ff @(posedge Clk) begin
        gain_env_q <= gain_env[31:16];
        audio_sig  <= scaled_sample[31:0];
    end
endmodule
