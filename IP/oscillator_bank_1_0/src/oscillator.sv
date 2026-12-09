module oscillator(
    input  logic Clk,
    input  logic reset,
    input  logic [23:0] count_increment,
    input  logic signed [15:0] sample,
    input  logic [15:0] gain,               // Unsigned Q0.16 linear gain (0xFFFF ~= unity), see velocity_gain_128x16.mem

    output logic signed [31:0] audio_sig,   // sample * gain, full scale at 2^31
    output logic [31:0] counter
);
    // 17x17 signed multiply: gain gets a zero sign bit so it stays positive.
    // |sample * gain| < 2^15 * 2^16 = 2^31, so the product always fits in 32 signed bits.
    logic signed [32:0] scaled_sample;
    logic signed [31:0] scaled_sample_q;

    // Update phase
    always_ff @(posedge Clk) begin
        if (reset)
            counter <= 32'b0;
        else
            counter <= counter + count_increment;
    end

    // Scale sample by gain
    assign scaled_sample = sample * $signed({1'b0, gain});

    // Pipelining DSP operation
    always_ff @(posedge Clk) begin
        scaled_sample_q <= scaled_sample[31:0];
    end

    assign audio_sig = scaled_sample_q;
endmodule
