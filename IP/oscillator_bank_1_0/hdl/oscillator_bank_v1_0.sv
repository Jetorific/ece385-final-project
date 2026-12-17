`timescale 1 ns / 1 ps

// common_pkg (ADSR state_t) is declared in ADSR.sv, which is first in the compile order.

 module oscillator_bank_v1_0
    import common_pkg::*;
 #(
    // Users to add parameters here
    parameter int NUM_OSCILLATORS = 32,

    

    // User parameters ends
    // Do not modify the parameters beyond this line

    parameter int C_S00_AXI_DATA_WIDTH = 32,
    parameter int C_S00_AXI_ADDR_WIDTH = 14 // 16KB: regs at 0x0000, user wavetable BRAM at 0x2000-0x3FFF
)(
    // Users to add ports here
    input logic [15:0] sw,
    input logic req_toggle, // Toggled when audio interface requests a sample
    
    output logic signed [31:0] audio_hold,
    output logic ack_toggle, // Toggled when there is a valid sample for the audio interface

    // User ports ends
    // Do not modify the ports beyond this line

    input  logic                                   s00_axi_aclk,
    input  logic                                   s00_axi_aresetn,
    input  logic [C_S00_AXI_ADDR_WIDTH-1:0]        s00_axi_awaddr,
    input  logic [2:0]                             s00_axi_awprot,
    input  logic                                   s00_axi_awvalid,
    output logic                                   s00_axi_awready,
    input  logic [C_S00_AXI_DATA_WIDTH-1:0]        s00_axi_wdata,
    input  logic [(C_S00_AXI_DATA_WIDTH/8)-1:0]    s00_axi_wstrb,
    input  logic                                   s00_axi_wvalid,
    output logic                                   s00_axi_wready,
    output logic [1:0]                             s00_axi_bresp,
    output logic                                   s00_axi_bvalid,
    input  logic                                   s00_axi_bready,
    input  logic [C_S00_AXI_ADDR_WIDTH-1:0]        s00_axi_araddr,
    input  logic [2:0]                             s00_axi_arprot,
    input  logic                                   s00_axi_arvalid,
    output logic                                   s00_axi_arready,
    output logic [C_S00_AXI_DATA_WIDTH-1:0]        s00_axi_rdata,
    output logic [1:0]                             s00_axi_rresp,
    output logic                                   s00_axi_rvalid,
    input  logic                                   s00_axi_rready
);
    initial assert (NUM_OSCILLATORS >= 8 && (NUM_OSCILLATORS & (NUM_OSCILLATORS-1)) == 0)
        else $fatal(1, "NUM_OSCILLATORS must be a power of 2 and >= 8");

    // Requires NUM_OSCILLATORS >= 8.
    localparam int NUM_OSC_LOG2 = $clog2(NUM_OSCILLATORS);
    
    // Number of wavetables to concatenate into wavetable
    localparam int NUM_WAVETABLES = 4;
    localparam int USER_NUM_WAVETABLES = 4;

    // Using axi clock and reset but assigning them to these names which align with what they were from before
    logic Clk;
    logic reset;
    
    logic [31:0] midi_data;
    logic [31:0] vol_data;
    logic midi_valid; // High for one clock cycle when new valid midi_data is first valid

    // User wavetable BRAM write port (driven by AXI)
    logic [10:0] bram_addr;
    logic [31:0] bram_data;
    logic [3:0]  bram_strb;

    // ADSR parameter registers, 8 of each, selected by sw[15:13] (same bits as wavetable select)
    logic [7:0][31:0] attack_steps, decay_factor, sustain_levels, release_factor;

    oscillator_bank_v1_0_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) oscillator_bank_v1_0_S00_AXI_inst (
        .midi_valid(midi_valid),
        .midi_data(midi_data),
        .vol_data(vol_data),
        .bram_addr(bram_addr),
        .bram_data_out(bram_data),
        .bram_strb(bram_strb),
        .attack_steps(attack_steps),
        .decay_steps(decay_factor),
        .sustain_levels(sustain_levels),
        .release_steps(release_factor),

        .S_AXI_ACLK    (s00_axi_aclk),
        .S_AXI_ARESETN (s00_axi_aresetn),
        .S_AXI_AWADDR  (s00_axi_awaddr),
        .S_AXI_AWPROT  (s00_axi_awprot),
        .S_AXI_AWVALID (s00_axi_awvalid),
        .S_AXI_AWREADY (s00_axi_awready),
        .S_AXI_WDATA   (s00_axi_wdata),
        .S_AXI_WSTRB   (s00_axi_wstrb),
        .S_AXI_WVALID  (s00_axi_wvalid),
        .S_AXI_WREADY  (s00_axi_wready),
        .S_AXI_BRESP   (s00_axi_bresp),
        .S_AXI_BVALID  (s00_axi_bvalid),
        .S_AXI_BREADY  (s00_axi_bready),
        .S_AXI_ARADDR  (s00_axi_araddr),
        .S_AXI_ARPROT  (s00_axi_arprot),
        .S_AXI_ARVALID (s00_axi_arvalid),
        .S_AXI_ARREADY (s00_axi_arready),
        .S_AXI_RDATA   (s00_axi_rdata),
        .S_AXI_RRESP   (s00_axi_rresp),
        .S_AXI_RVALID  (s00_axi_rvalid),
        .S_AXI_RREADY  (s00_axi_rready)
    );
    

    // freelist variables
    logic [NUM_OSC_LOG2-1:0] freelist_head;
    logic freelist_free [NUM_OSCILLATORS];
    logic [NUM_OSC_LOG2-1:0] freelist_next [NUM_OSCILLATORS];
    logic [NUM_OSC_LOG2-1:0] freelist_prev [NUM_OSCILLATORS];

    logic [23:0] midi_rom [0:127];
    logic [15:0] velocity_gain [0:127];


    logic signed [15:0] wavetable [0:2048*NUM_WAVETABLES-1];
    // User wavetables live in blk_mem_gen_0 (see instance below):
    //   1024 16-bit samples per table, packed 2 per 32-bit word -> 512 words per table, 2048 words total

    logic signed [31:0] audio_sig;

    // Oscillator data
    logic [6:0]                 voice_note      [0:NUM_OSCILLATORS-1];
    logic [15:0]                voice_velocity  [0:NUM_OSCILLATORS-1];
    logic [3:0]                 voice_channel   [0:NUM_OSCILLATORS-1];
    logic [23:0]                count_increment [0:NUM_OSCILLATORS-1];
    logic                       voice_gate      [0:NUM_OSCILLATORS-1];  // High while note is held
    logic [NUM_OSCILLATORS-1:0] osc_free;                               // One-cycle pulse from oscillator when release finishes
    logic [NUM_OSCILLATORS-1:0] free_pending;                           // Release finished, waiting for freelist
    logic [2:0]                 voice_instr     [0:NUM_OSCILLATORS-1];
    
    for (genvar i = 0; i < NUM_OSCILLATORS; i++) begin : g_voice_instr
        assign voice_instr[i] = voice_channel[i][2:0];   // {use_user, table[1:0]}
    end
    
    // ADSR data
    logic [39:0] sum [0:NUM_OSCILLATORS-1]; // To ADSR to go into next state logic
    logic [39:0] amp [0:NUM_OSCILLATORS-1]; // From ADSR
    state_t      states [0:NUM_OSCILLATORS-1]; // From ADSR
    logic [15:0] envelope_gain [0:NUM_OSCILLATORS-1]; // From ADSR


    logic [31:0] counter [0:NUM_OSCILLATORS-1];
    
    logic [NUM_OSC_LOG2-1:0] osc_switcher; // Switches between which oscillator is reading the wavetable
    
    // Read ROMs into memory
    initial begin
        $readmemh("velocity_gain_128x16.mem", velocity_gain, 0, 127);
        $readmemh("midi_wavetable_counts.mem", midi_rom, 0, 127);
        $readmemh("sine_2048x16.mem", wavetable, 0, 2047);          // Concatenating wavetables
        $readmemh("smth2_2048x16.mem", wavetable, 2048, 4095);      //  ...
        $readmemh("sawtooth_2048x16.mem", wavetable, 4096, 6143);   //  ...
        $readmemh("smth3_2048x16.mem", wavetable, 6144, 8191);      //  ...
    end
    
    // MIDI input parsing
    logic [7:0] incoming_status;
    logic [6:0] incoming_note;
    logic [7:0] incoming_velocity;
    logic [3:0] incoming_channel;
    
    logic note_on_event;
    logic note_off_event;
    
    assign incoming_status   = midi_data[15:8];
    assign incoming_note     = midi_data[22:16];
    assign incoming_velocity = midi_data[31:24];
    assign incoming_channel  = incoming_status[3:0];
    assign Clk = s00_axi_aclk;
    assign reset = ~s00_axi_aresetn;
    
    assign note_on_event =
        midi_valid &&
        (incoming_status[7:4] == 4'h9) &&
        (incoming_velocity != 8'h00);
    
    assign note_off_event =
        midi_valid &&
        (
            (incoming_status[7:4] == 4'h8) ||
            (
                (incoming_status[7:4] == 4'h9) &&
                (incoming_velocity == 8'h00)
            )
        );
    
    // Find existing match for incoming note (to turn it off or update its velocity)
    logic match_found;
    logic [NUM_OSC_LOG2-1:0] match_index;
    
    always_comb begin
        match_found = 1'b0;
        match_index = '0;
    
        for (int i = 0; i < NUM_OSCILLATORS; i++) begin
            if (!match_found &&
                !freelist_free[i] &&
                (voice_note[i] == incoming_note) &&
                (voice_channel[i] == incoming_channel)) begin
    
                match_found = 1'b1;
                match_index = NUM_OSC_LOG2'(i);
            end
        end
    end
    
    logic match_found_q, note_on_event_q, note_off_event_q;
    logic [6:0] incoming_note_q;
    logic [7:0] incoming_velocity_q;
    logic [3:0] incoming_channel_q;
    logic [NUM_OSC_LOG2-1:0] match_index_q;
    
    // Pipelining match_found, match_index, note_on_event, note_off_event,
    //   incoming_note, incoming_velocity, incoming_channel
    always_ff @(posedge Clk) begin
        if (reset) begin
            match_found_q <= 1'b0;
            note_on_event_q <= 1'b0;
            note_off_event_q <= 1'b0;
            match_index_q <= 'b0;
        end else begin
            match_found_q <= match_found;
            note_on_event_q <= note_on_event;
            note_off_event_q <= note_off_event;
            match_index_q <= match_index;
        end
        
        // Nothing uses these until a MIDI message comes through
        incoming_note_q     <= incoming_note;
        incoming_velocity_q <= incoming_velocity;
        incoming_channel_q  <= incoming_channel;
    end
    
    // freelist logic
    logic allocate_request;
    logic release_request;
    logic free_request;
    logic update_existing_request;
    
    logic [NUM_OSC_LOG2-1:0] freelist_freethis;
    logic [NUM_OSC_LOG2-1:0] freelist_following;
    logic [NUM_OSC_LOG2-1:0] freelist_previous;
    logic [NUM_OSC_LOG2-1:0] freelist_oldhead;
    logic [NUM_OSC_LOG2-1:0] freelist_previous2;

    logic                    free_sel_valid, free_sel_valid_q, free_sel_valid_qq;
    logic [NUM_OSC_LOG2-1:0] free_sel_idx, free_sel_idx_q;
    logic [NUM_OSC_LOG2-1:0] stage2_oldhead;
    logic                    freelist_changed_q;  // Freelist was modified last cycle, stage 2 helpers are stale

    always_comb begin
        // freelist drivers
        allocate_request =
            note_on_event_q &&
            !match_found_q;
        update_existing_request =
            note_on_event_q &&
            match_found_q;
        release_request =
            note_off_event_q &&
            match_found_q;

        // Pick the lowest pending oscillator to free (registered below, stage 1)
        free_sel_valid = 1'b0;
        free_sel_idx   = '0;
        for (int i = NUM_OSCILLATORS-1; i >= 0; i--) begin
            if (free_pending[i]) begin
                free_sel_valid = 1'b1;
                free_sel_idx   = NUM_OSC_LOG2'(i);
            end
        end

        // Stage 3: commit the free using the registered helpers. Skip if the freelist changed since the
        // helpers were looked up, the voice was retriggered, or a note-on is being matched/handled
        // (match_found is pipelined, so freeing during the match cycle could retrigger a freed voice).
        free_request =
            free_sel_valid_qq &&
            free_pending[freelist_freethis] &&
            !freelist_changed_q &&
            !note_on_event &&
            !note_on_event_q;
    end

    // Free path pipeline for timing (frees are rare, a few cycles of latency is fine)
    //   stage 1: register selected oscillator, stage 2: register its freelist neighbors
    always_ff @(posedge Clk) begin
        if (reset) begin
            free_sel_valid_q   <= 1'b0;
            free_sel_valid_qq  <= 1'b0;
            freelist_changed_q <= 1'b0;
        end else begin
            free_sel_valid_q   <= free_sel_valid;
            free_sel_valid_qq  <= free_sel_valid_q;
            freelist_changed_q <= allocate_request || free_request;
        end
        free_sel_idx_q     <= free_sel_idx;
        freelist_freethis  <= free_sel_idx_q;
        freelist_previous  <= freelist_prev[free_sel_idx_q];
        freelist_following <= freelist_next[free_sel_idx_q];
        freelist_oldhead   <= stage2_oldhead;
        freelist_previous2 <=
            (stage2_oldhead == freelist_next[free_sel_idx_q])
            ? freelist_prev[free_sel_idx_q]
            : freelist_prev[stage2_oldhead];
    end
    assign stage2_oldhead =
        (free_sel_idx_q == freelist_head)
        ? freelist_next[free_sel_idx_q]
        : freelist_head;

    always_ff @(posedge Clk) begin
        if (reset) begin
            freelist_head <= 'b0;
            for (int i = 0; i < NUM_OSCILLATORS; i++) begin
                freelist_free[i] <= 1'b1;
                freelist_next[i] <= (i+1 == NUM_OSCILLATORS) ? 'b0 : (i+1);
                freelist_prev[i] <= (i == 'b0) ? (NUM_OSCILLATORS-1) : (i-1);
            end
        end else begin
            if (allocate_request) begin
                freelist_free[freelist_head] <= 1'b0;                       // Allocate oscillator at head
                freelist_head <= freelist_next[freelist_head];              // Move head to next free oscillator
            end else if (free_request) begin
                // Unlink the selected node
                freelist_next[freelist_previous] <= freelist_following;     // Update previous oscillator's next
                freelist_prev[freelist_following] <= freelist_previous;     // Update next oscillators prev
                
                // Insert it before oldhead
                freelist_next[freelist_previous2] <= freelist_freethis;     // Update previous2's next to newly freed oscillator
                freelist_prev[freelist_freethis] <= freelist_previous2;     // Update newly freed oscillator's prev to previous2
                freelist_next[freelist_freethis] <= freelist_oldhead;       // Update newly freed oscillator's next to oldhead
                freelist_prev[freelist_oldhead] <= freelist_freethis;       // Update oldhead's prev to newly freed oscillator
                
                freelist_head <= freelist_freethis;                         // Head moves to newly freed oscillator
                freelist_free[freelist_freethis] <= 1'b1;                   // Free oscillator
            end
        end
    end
    
    // Track oscillators that finished release. A retrigger cancels a pending free.
    always_ff @(posedge Clk) begin
        if (reset)
            free_pending <= '0;
        else begin
            for (int i = 0; i < NUM_OSCILLATORS; i++) begin
                if (update_existing_request && match_index_q == i)
                    free_pending[i] <= 1'b0;
                else if (osc_free[i])
                    free_pending[i] <= 1'b1;
                else if (free_request && freelist_freethis == i)
                    free_pending[i] <= 1'b0;
            end
        end
    end

    // MIDI control logic
    always_ff @(posedge Clk) begin
        if (reset) begin
            for (int i = 0; i < NUM_OSCILLATORS; i++) begin
                voice_note[i]     <= '0;
                voice_velocity[i] <= '0;
                voice_channel[i]  <= '0;
                voice_gate[i]     <= 1'b0;
            end
    
        end else begin
            if (allocate_request) begin
                voice_note[freelist_head]       <= incoming_note_q;
                voice_velocity[freelist_head]   <= velocity_gain[incoming_velocity_q[6:0]];
                voice_channel[freelist_head]    <= incoming_channel_q;
                count_increment[freelist_head]  <= midi_rom[incoming_note_q]; // Update count increment only when new note is allocated
                voice_gate[freelist_head]       <= 1'b1;

            end else if (update_existing_request) begin
                voice_velocity[match_index_q] <= velocity_gain[incoming_velocity_q[6:0]];
                voice_gate[match_index_q]     <= 1'b1;  // Retrigger attack from current level

            end else if (release_request) begin
                voice_gate[match_index_q]     <= 1'b0;  // Start release, oscillator frees itself when done
            end

            if (free_request) begin
                voice_velocity[freelist_freethis]  <= 16'h0000;
                count_increment[freelist_freethis] <= 'b0; // Stop counter from running while oscillator is free
            end
        end
    end








    // Per-voice freshness tracking
    state_t                     states_q   [0:NUM_OSCILLATORS-1];
    logic [NUM_OSCILLATORS-1:0] sum_fresh_r;   // sticky within a state
    logic [NUM_OSCILLATORS-1:0] sum_fresh;     // effective flag fed to the ADSRs

    always_comb begin
        for (int i = 0; i < NUM_OSCILLATORS; i++)
            // Combinational mask: in the first cycle of a new state, states != states_q,
            // so a stale flag can never be consumed
            sum_fresh[i] = sum_fresh_r[i] && (states[i] == states_q[i]);
    end
    

    generate
        for (genvar i = 0; i < NUM_OSCILLATORS; i++) begin : gen_oscillators
    
            // Each oscillator reads the shared wavetable with its own counter/phase
    //            assign osc_sample[i] = wavetable[counter[i][31:21]];
            oscillator u_oscillator (
                .Clk             (Clk),
                .reset           (reset),
                .count_increment (count_increment[i]),
                .counter         (counter[i])
            );

            adsr u_adsr (
                .clk             (Clk),
                .reset           (reset),
                .gate            (voice_gate[i]),
                .sustain_level(sustain_levels[voice_instr[i]]),
                .sum             (sum[i]),
                .sum_fresh       (sum_fresh[i]),
                .amp             (amp[i]),
                .state           (states[i]),
                .envelope        (envelope_gain[i]),
                .free            (osc_free[i])
            );
    
        end
    endgenerate
    
    
    localparam int MIX_SHIFT = NUM_OSC_LOG2; // log2(NUM_OSCILLATORS) growth bits so the sum can't overflow
    localparam int LOWER_CEIL_BY = 4;
    localparam int MIX_WIDTH = 32 + MIX_SHIFT + 2;   // 32 voices of up to +/-2^32 each need 38 bits; 1 spare
    // Mix is clipped to +/-2^CLIP_MSB. Wide signed constants, since 2^CLIP_MSB doesn't fit in a 32-bit int.
    localparam int CLIP_MSB = MIX_WIDTH - 1 - LOWER_CEIL_BY;
    localparam logic signed [MIX_WIDTH-1:0] UPPER_CEIL =  (MIX_WIDTH'(1) <<< CLIP_MSB) - 1;
    localparam logic signed [MIX_WIDTH-1:0] LOWER_CEIL = -(MIX_WIDTH'(1) <<< CLIP_MSB);
    initial assert (LOWER_CEIL_BY >= 0 && LOWER_CEIL_BY <= MIX_SHIFT)
        else $fatal(1, "LOWER_CEIL_BY must be between 0 and log2(NUM_OSCILLATORS)");

    logic signed [MIX_WIDTH-1:0] mix_sum;
    logic signed [MIX_WIDTH-1:0] mix_accumulator;

    
    // Pipelining for wavetable reads
    logic [10+$clog2(NUM_WAVETABLES):0] rd_addr_q;
    logic [8+$clog2(USER_NUM_WAVETABLES):0] rd_addr_user_q;
    logic signed [15:0] rd_data_hr;   // High-res wavetable sample (registered, valid in stage 2)
    logic signed [15:0] rd_data;      // Selected sample (valid in stage 2)
    logic [31:0] user_word;           // BRAM read data, two packed samples (valid in stage 2)
    logic half_sel_q0, half_sel_q1;   // Which 16-bit half of the user word to use
    logic use_user_q0, use_user_q1;   // sw[13] pipelined
    logic [NUM_OSC_LOG2-1:0] idx_q0, idx_q1, idx_q2, idx_q3, idx_q4;

    // Stage 0 envelope update: one voice per clock, so all voices share one multiplier.
    // Decay/release factor format: [13:8] = shift s (>= 16), [7:0] = mantissa m; each update does amp -= amp * m * 2^-s.
    // Mux the factor first so DECAY and RELEASE share the same multiply.
    
    logic [2:0] instr0;
    assign instr0 = voice_instr[osc_switcher];
    
    logic [31:0] env_factor0, att0;
    always_comb begin
        env_factor0 = (states[osc_switcher] == RELEASE)
                      ? release_factor[instr0] : decay_factor[instr0];
        att0        = attack_steps[instr0];
    end

    // Envelope update pipeline (E0-E4): sum for a voice lands 5 clocks after its amp is sampled
    logic [NUM_OSC_LOG2-1:0] e_idx0, e_idx1, e_idx2, e_idx3;
    state_t      e_st0, e_st1, e_st2, e_st3;
    logic [39:0] e_amp0, e_amp1, e_amp2;
    logic [7:0]  e_mant0;
    logic [5:0]  e_sh0, e_sh1;
    logic [31:0] e_att0;
    logic [39:0] e_att1, e_att2;
    logic [31:0] e_prod1;
    logic [39:0] e_dec2, e_sum3;

    always_ff @(posedge Clk) begin
        // E0: pick the voice
        e_idx0  <= osc_switcher;
        e_st0   <= states[osc_switcher];
        e_amp0  <= amp[osc_switcher];
        e_mant0 <= env_factor0[7:0];
        e_sh0   <= env_factor0[13:8] - 6'd16;   // Don't need the full shift by s because amp already dropped 16 bits
        e_att0  <= att0;
        // E1: multiply and attack add
        e_idx1  <= e_idx0;  e_st1 <= e_st0;  e_amp1 <= e_amp0;  e_sh1 <= e_sh0;
        e_prod1 <= e_amp0[39:16] * e_mant0;
        e_att1  <= e_amp0 + e_att0;
        // E2: shift
        e_idx2  <= e_idx1;  e_st2 <= e_st1;  e_amp2 <= e_amp1;  e_att2 <= e_att1;
        e_dec2  <= 40'(e_prod1 >> e_sh1);
        // E3: subtract / select
        e_idx3  <= e_idx2;  e_st3 <= e_st2;
        e_sum3  <= (e_st2 == ATTACK) ? e_att2 : (e_amp2 - e_dec2);
    end

    // E4: write back. IDLE and SUSTAIN don't need a new sum, so it holds its value
    always_ff @(posedge Clk) begin
        if (reset) begin
            for (int i = 0; i < NUM_OSCILLATORS; i++)
                sum[i] <= '0;
        end else if (e_st3 == ATTACK || e_st3 == DECAY || e_st3 == RELEASE) begin
            sum[e_idx3] <= e_sum3;
        end
    end
    
    // Feelin fresh
    always_ff @(posedge Clk) begin
        if (reset) begin
            sum_fresh_r <= '0;
            for (int i = 0; i < NUM_OSCILLATORS; i++) states_q[i] <= IDLE;
        end else begin
            for (int i = 0; i < NUM_OSCILLATORS; i++) begin
                states_q[i] <= states[i];
                if (states[i] != states_q[i]) sum_fresh_r[i] <= 1'b0;   // new state
            end
            // E4 write-back counts only if it was computed in the voice's current state
            if ((e_st3 == ATTACK || e_st3 == DECAY || e_st3 == RELEASE) &&
                e_st3 == states[e_idx3] && e_st3 == states_q[e_idx3])
                sum_fresh_r[e_idx3] <= 1'b1;
        end
    end
    
    always_ff @(posedge Clk) begin
        // Stage 0: select oscillator, register the address
        rd_addr_q      <= {instr0[1:0], counter[osc_switcher][31:21]};
        rd_addr_user_q <= {instr0[1:0], counter[osc_switcher][31:23]}; // Half as many samples, two per word
        half_sel_q0    <= counter[osc_switcher][22];
        use_user_q0    <= instr0[2];
        idx_q0         <= osc_switcher;
        // Stage 1: read from high-res wavetable (BRAM read of rd_addr_user_q happens in parallel)
        rd_data_hr     <= wavetable[rd_addr_q];
        // At same time user_word is now valid from BRAM
        half_sel_q1    <= half_sel_q0;
        use_user_q1    <= use_user_q0;
        idx_q1         <= idx_q0;
    end

    // User wavetable BRAM: port A written from AXI, port B read by oscillators (1 cycle read latency)
    blk_mem_gen_0 user_wavetables (
        .clka  (Clk),
        .ena   (1'b1),
        .wea   (bram_strb),
        .addra (bram_addr),
        .dina  (bram_data),
        .clkb  (Clk),
        .enb   (1'b1),
        .addrb (rd_addr_user_q),
        .doutb (user_word)
    );

    // Stage 2: select between user drawn tables (sw[13]) or high-res tables
    always_comb begin
        if (use_user_q1)
            rd_data = half_sel_q1 ? user_word[31:16] : user_word[15:0];
        else
            rd_data = rd_data_hr;
    end

    // Stage 4 envelope product: signed 24 x 17 bits needs 41 bits. Full scale is 2^23 * 2^16 = 2^39,
    // so after >>> 7 one voice contributes up to +/-2^32 to the mix.
    logic signed [15:0] sample_q2;
    logic [15:0]        vel_q2;
    logic signed [31:0] scaled_q3;
    logic [15:0]        env_q3;
    logic signed [40:0] env_prod_q4;
    logic signed [MIX_WIDTH+1:0] mix_raw;   // 24-bit mix x 17-bit volume = 41 bits; the clip brings it back to MIX_WIDTH

    always_ff @(posedge Clk) begin
        if (reset) begin
            osc_switcher    <= 'b0;
            mix_sum         <= '0;
            mix_accumulator <= '0;
            mix_raw         <= '0;
        end else begin
            // Stage 2: register the new sample and this voice's velocity
            sample_q2 <= rd_data; // Implement linear or hermite interpolation later
            vel_q2    <= voice_velocity[idx_q1];
            idx_q2 <= idx_q1;
            // Stage 3: multiply by velocity
            scaled_q3 <= sample_q2 * $signed({1'b0, vel_q2});
            env_q3    <= envelope_gain[idx_q2];
            idx_q3 <= idx_q2;
            // Stage 4: multiply by envelope
            env_prod_q4 <= $signed(scaled_q3[31:8]) * $signed({1'b0, env_q3});
            idx_q4 <= idx_q3;
            // Stage 5: accumulate; the clip runs one cycle later, off the accumulator path
            if (idx_q4 == 0) begin
                // Master volume, Q1.15: 0x8000 = 1.0, 0xFFFF = ~2.0. Top 24 bits of the mix x volume / 2^15 keeps
                // the mix's scale. $signed: a part-select is unsigned, which would make the multiply unsigned.
                mix_raw         <= $signed(mix_accumulator[MIX_WIDTH-1 -: 24]) * $signed({1'b0, vol_data[15:0]});
                mix_accumulator <= MIX_WIDTH'(env_prod_q4 >>> 7);
            end else begin
                mix_accumulator <= mix_accumulator + MIX_WIDTH'(env_prod_q4 >>> 7);
            end

            if (mix_raw > UPPER_CEIL)
                mix_sum <= UPPER_CEIL;
            else if (mix_raw < LOWER_CEIL)
                mix_sum <= LOWER_CEIL;
            else
                mix_sum <= MIX_WIDTH'(mix_raw);   // In range here, so dropping the top bits loses nothing

            osc_switcher <= (osc_switcher == NUM_OSCILLATORS-1) ? '0 : osc_switcher + 1'b1;
        end
    end

    // One full-scale voice (+/-2^32 in the mix) comes out at +/-2^(32-MIX_SHIFT), e.g. 1/16 of full scale with 32 voices.
    // The clip at +/-2^CLIP_MSB caps the output at +/-2^(CLIP_MSB-MIX_SHIFT) = +/-2^(33-LOWER_CEIL_BY).
    assign audio_sig = mix_sum[MIX_WIDTH-1-2:MIX_SHIFT];






    logic signed [31:0] audio_mix_q;   // registered mixed sample
    (* ASYNC_REG = "TRUE" *) logic [2:0] req_sync; // Prevent unwanted optimizations for the CDC (Clock Domain Crossing)
    
    always_ff @(posedge Clk) begin
        if (reset) begin
            ack_toggle <= 1'b0;
            req_sync <= 3'b0;
            audio_hold  <= '0;
            audio_mix_q <= '0;
        end else begin
            audio_mix_q <= audio_sig;              // optionally pipeline further
            req_sync    <= {req_sync[1:0], req_toggle};   // req_toggle from audio domain. May be metastable, so req_sync[1] has the settled value and req_sync[2] has the previous settled value.
            if (req_sync[2] ^ req_sync[1]) begin
                audio_hold <= audio_mix_q;
                ack_toggle <= ~ack_toggle;
            end
        end
    end

endmodule