// Per-voice phase accumulator. Wavetable lookup, gain and envelope are done in the
// shared, time-multiplexed pipeline in oscillator_bank_v1_0.sv.
module oscillator(
    input  logic Clk,
    input  logic reset,
    input  logic [23:0] count_increment,
    output logic [31:0] counter
);
    // Update phase
    always_ff @(posedge Clk) begin
        if (reset)
            counter <= 32'b0;
        else
            counter <= counter + count_increment;
    end
endmodule
