module oscillator(
    input  logic Clk,
    input  logic reset,
    input  logic [23:0] count_increment,
    input  logic signed [15:0] sample,
    input  logic [15:0] gain,               // Unsigned Q0.16 linear gain (0xFFFF ~= unity), see velocity_gain_128x16.mem

    // ADSR
    input  logic gate,                      // High while the note is held
    input  logic [31:0] attack_step,
    input  logic [31:0] decay_factor,
    input  logic [31:0] sustain_level,
    input  logic [31:0] release_factor,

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
endmodule
