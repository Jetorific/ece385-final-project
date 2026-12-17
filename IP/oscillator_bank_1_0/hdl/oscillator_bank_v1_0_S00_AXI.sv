`timescale 1 ns / 1 ps

module oscillator_bank_v1_0_S00_AXI #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line

    parameter int C_S_AXI_DATA_WIDTH = 32,
    parameter int C_S_AXI_ADDR_WIDTH = 14 // 16KB, check doc for memory map
)(
    
    // User wavetable BRAM write port (blk_mem_gen_0 port A)
    output logic [10:0]                         bram_addr,
    output logic [31:0]                         bram_data_out,
    output logic [3:0]                          bram_strb,     // Byte write enables, all 0 when not writing BRAM

    
    output logic [31:0] midi_data,
    output logic [31:0] vol_data,
    output logic midi_valid,

    // ADSR parameter registers, 8 each, indexed by sw[15:13]:
    //   attack  slv_reg[8..15]  (0x020-0x03C)   decay   slv_reg[16..23] (0x040-0x05C)
    //   sustain slv_reg[24..31] (0x060-0x07C)   release slv_reg[32..39] (0x080-0x09C)
    output logic [7:0][31:0] attack_steps,
    output logic [7:0][31:0] decay_steps,
    output logic [7:0][31:0] sustain_levels,
    output logic [7:0][31:0] release_steps,
    // User ports ends
    // Do not modify the ports beyond this line

    input  logic                                S_AXI_ACLK,
    input  logic                                S_AXI_ARESETN,   // active low
    input  logic [C_S_AXI_ADDR_WIDTH-1:0]       S_AXI_AWADDR,
    input  logic [2:0]                          S_AXI_AWPROT,
    input  logic                                S_AXI_AWVALID,
    output logic                                S_AXI_AWREADY,
    input  logic [C_S_AXI_DATA_WIDTH-1:0]       S_AXI_WDATA,
    input  logic [(C_S_AXI_DATA_WIDTH/8)-1:0]   S_AXI_WSTRB,
    input  logic                                S_AXI_WVALID,
    output logic                                S_AXI_WREADY,
    output logic [1:0]                          S_AXI_BRESP,
    output logic                                S_AXI_BVALID,
    input  logic                                S_AXI_BREADY,
    input  logic [C_S_AXI_ADDR_WIDTH-1:0]       S_AXI_ARADDR,
    input  logic [2:0]                          S_AXI_ARPROT,
    input  logic                                S_AXI_ARVALID,
    output logic                                S_AXI_ARREADY,
    output logic [C_S_AXI_DATA_WIDTH-1:0]       S_AXI_RDATA,
    output logic [1:0]                          S_AXI_RRESP,
    output logic                                S_AXI_RVALID,
    input  logic                                S_AXI_RREADY
);

    // AXI4-Lite handshake registers
    logic [C_S_AXI_ADDR_WIDTH-1:0] axi_awaddr;
    logic                          axi_awready;
    logic                          axi_wready;
    logic [1:0]                    axi_bresp;
    logic                          axi_bvalid;
    logic [C_S_AXI_ADDR_WIDTH-1:0] axi_araddr;
    logic                          axi_arready;
    logic [C_S_AXI_DATA_WIDTH-1:0] axi_rdata;
    logic [1:0]                    axi_rresp;
    logic                          axi_rvalid;

    // ADDR_LSB = 2 for 32-bit registers, 3 for 64-bit
    localparam int ADDR_LSB          = (C_S_AXI_DATA_WIDTH/32) + 1;
    localparam int OPT_MEM_ADDR_BITS = 5;                 // 6 bits -> 64 registers
    localparam int NUM_REGS          = 2**(OPT_MEM_ADDR_BITS+1);

    // For BRAM addressing
    localparam int IDX_WIDTH = C_S_AXI_ADDR_WIDTH - ADDR_LSB; // Word address width
    localparam int BRAM_BASE_IDX = 'h800;  // Word index 0x800 = byte address 0x2000
    localparam int BRAM_DEPTH    = 'h800;  // 2048 words -> byte addresses 0x2000-0x3FFF

    // Slave register file (slv_reg[0] .. slv_reg[63])
    logic [C_S_AXI_DATA_WIDTH-1:0] slv_reg [NUM_REGS];

    logic                          slv_reg_rden;
    logic                          slv_reg_wren;
    logic [C_S_AXI_DATA_WIDTH-1:0] reg_data_out;
    logic                          aw_en;

    logic [IDX_WIDTH-1:0]    wr_idx, rd_idx;
    assign wr_idx = axi_awaddr[ADDR_LSB +: IDX_WIDTH];
    assign rd_idx = axi_araddr[ADDR_LSB +: IDX_WIDTH];

    logic rd_is_reg, wr_is_reg, wr_is_bram;
    assign rd_is_reg  = (rd_idx < NUM_REGS);
    assign wr_is_reg  = (wr_idx < NUM_REGS);
    assign wr_is_bram = axi_awaddr[13];     // Byte addresses 0x2000-0x3FFF

    // I/O connections
    assign S_AXI_AWREADY = axi_awready;
    assign S_AXI_WREADY  = axi_wready;
    assign S_AXI_BRESP   = axi_bresp;
    assign S_AXI_BVALID  = axi_bvalid;
    assign S_AXI_ARREADY = axi_arready;
    assign S_AXI_RDATA   = axi_rdata;
    assign S_AXI_RRESP   = axi_rresp;
    assign S_AXI_RVALID  = axi_rvalid;

    // axi_awready: one cycle pulse when AWVALID and WVALID are both present
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_awready <= 1'b0;
            aw_en       <= 1'b1;
        end else begin
            if (!axi_awready && S_AXI_AWVALID && S_AXI_WVALID && aw_en) begin
                axi_awready <= 1'b1;
                aw_en       <= 1'b0;
            end else if (S_AXI_BREADY && axi_bvalid) begin
                aw_en       <= 1'b1;
                axi_awready <= 1'b0;
            end else begin
                axi_awready <= 1'b0;
            end
        end
    end

    // Latch the write address
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN)
            axi_awaddr <= '0;
        else if (!axi_awready && S_AXI_AWVALID && S_AXI_WVALID && aw_en)
            axi_awaddr <= S_AXI_AWADDR;
    end

    // axi_wready
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN)
            axi_wready <= 1'b0;
        else if (!axi_wready && S_AXI_WVALID && S_AXI_AWVALID && aw_en)
            axi_wready <= 1'b1;
        else
            axi_wready <= 1'b0;
    end

    // Register write, honoring byte strobes
    assign slv_reg_wren = axi_wready && S_AXI_WVALID && axi_awready && S_AXI_AWVALID;

    always_ff @(posedge S_AXI_ACLK) begin
        midi_valid <= 0;
    
        if (!S_AXI_ARESETN) begin
            for (int i = 0; i < NUM_REGS; i++)
                slv_reg[i] <= '0;
            // Default envelope: instant attack, full sustain, instant release (plain on/off gate)
            for (int i = 0; i < 8; i++) begin
                slv_reg[8+i]  <= 32'hFFFF_FFFF;
                slv_reg[24+i] <= 32'h8000_0000;
                slv_reg[32+i] <= 32'hFFFF_FFFF;
            end
            slv_reg[1] <= 32'h0000_8000;   // Master volume 1.0 (Q1.15)
        end else if (slv_reg_wren && wr_is_reg) begin
            // Writing to MIDI, use as midi toggle, set midi_valid high for one clock
            if (wr_idx == 0) begin
                midi_valid <= 1;
            end
            for (int b = 0; b < C_S_AXI_DATA_WIDTH/8; b++)
                if (S_AXI_WSTRB[b])
                    slv_reg[wr_idx][b*8 +: 8] <= S_AXI_WDATA[b*8 +: 8];
        end
    end

    // BRAM write: drive port A directly during the write handshake cycle.
    // The BRAM samples wea/addra/dina on the same edge the slave registers would.
    assign bram_addr     = wr_idx[10:0];   // Offset within BRAM (base 0x800 is word-aligned to bit 11)
    assign bram_data_out = S_AXI_WDATA;
    assign bram_strb     = (slv_reg_wren && wr_is_bram) ? S_AXI_WSTRB : 4'b0000;

    // Write response
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_bvalid <= 1'b0;
            axi_bresp  <= 2'b00;
        end else begin
            if (axi_awready && S_AXI_AWVALID && !axi_bvalid && axi_wready && S_AXI_WVALID) begin
                axi_bvalid <= 1'b1;
                axi_bresp  <= 2'b00;        // OKAY
            end else if (S_AXI_BREADY && axi_bvalid) begin
                axi_bvalid <= 1'b0;
            end
        end
    end

    // axi_arready and read address latch
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_arready <= 1'b0;
            axi_araddr  <= '0;
        end else if (!axi_arready && S_AXI_ARVALID) begin
            axi_arready <= 1'b1;
            axi_araddr  <= S_AXI_ARADDR;
        end else begin
            axi_arready <= 1'b0;
        end
    end

    // Read data valid
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_rvalid <= 1'b0;
            axi_rresp  <= 2'b00;
        end else if (axi_arready && S_AXI_ARVALID && !axi_rvalid) begin
            axi_rvalid <= 1'b1;
            axi_rresp  <= 2'b00;            // OKAY
        end else if (axi_rvalid && S_AXI_RREADY) begin
            axi_rvalid <= 1'b0;
        end
    end

    // Read mux. To return a hardware status value for a register, replace
    // that register's entry here (see the note below).
    assign slv_reg_rden = axi_arready & S_AXI_ARVALID & ~axi_rvalid;

    always_comb begin
        reg_data_out = rd_is_reg ? slv_reg[rd_idx[OPT_MEM_ADDR_BITS:0]] : '0; // BRAM is write-only over AXI
    end

    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN)
            axi_rdata <= '0;
        else if (slv_reg_rden)
            axi_rdata <= reg_data_out;
    end


    // User logic begins
    assign midi_data = slv_reg[0];
    assign vol_data = slv_reg[1];
    
    always_comb begin
        for (int i = 0; i < 8; i++) begin
            attack_steps[i]   = slv_reg[8+i];
            decay_steps[i]    = slv_reg[16+i];
            sustain_levels[i] = slv_reg[24+i];
            release_steps[i]  = slv_reg[32+i];
        end
    end
    // User logic ends

endmodule