`timescale 1 ns / 1 ps

module camera_controller_v1_0_S00_AXI #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line

    parameter int C_S_AXI_DATA_WIDTH = 32,
    parameter int C_S_AXI_ADDR_WIDTH = 13   // 8 KB: regs 0x000, waveform 0x400, debug text 0x1000-0x195F
)(
    // Users to add ports here
    output logic [7:0]                          threshold,
    output logic                                overlay_mask,
    output logic                                level_guide,
    output logic                                reset_frame_count,
    output logic                                capture_image,
    input  logic [31:0]                         frame_count,
    input  logic                                vs,
    input  logic                                hs,
    output logic [1:0]                          channel,
    
    output logic [9:0]                          tc_addr,
    input  logic [25:0]                         tc_data,

    output logic [11:0]                         wd_addr,
    output logic [8:0]                          wd_data,
    output logic                                wd_we,
    
    output logic [9:0]                          dbg_addr,
    output logic [31:0]                         dbg_data,
    output logic                                dbg_we,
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
    localparam int OPT_MEM_ADDR_BITS = 3;               // 4 bits -> 16 registers
    localparam int NUM_REGS          = 2**(OPT_MEM_ADDR_BITS+1);
    
    // For BRAM addressing
    localparam int IDX_WIDTH         = C_S_AXI_ADDR_WIDTH - ADDR_LSB;   // 10
    localparam int BRAM_BASE_IDX     = 256;             // Base of BRAM in memory map (0x100 word index, 0x400 byte index)
    localparam int BRAM_DEPTH        = 640;             // Number of entries in BRAM
    
    localparam int DEBUG_BASE_IDX    = 1024;            // Base of debug text in memory map (0x400 word index, 0x1000 byte index)
    localparam int DEBUG_DEPTH       = 600;             // (Number of characters)/4     (4 characters per word)

    // Slave register file (slv_reg[0] .. slv_reg[15])
    logic [C_S_AXI_DATA_WIDTH-1:0] slv_reg [NUM_REGS];

    logic                          slv_reg_rden;
    logic                          slv_reg_wren;
    logic [C_S_AXI_DATA_WIDTH-1:0] reg_data_out;
    logic                          aw_en;

    logic [IDX_WIDTH-1:0]    wr_idx, rd_idx;
    assign rd_idx = axi_araddr[ADDR_LSB +: IDX_WIDTH];
    assign wr_idx = axi_awaddr[ADDR_LSB +: IDX_WIDTH];
    
    logic rd_is_reg, rd_is_bram, wr_is_reg, wr_is_bram, wr_is_debug;
    assign rd_is_reg = (rd_idx < NUM_REGS);
    assign rd_is_bram = (rd_idx >= BRAM_BASE_IDX) && (rd_idx < BRAM_BASE_IDX + BRAM_DEPTH);
    assign wr_is_reg = (wr_idx < NUM_REGS);
    assign wr_is_bram = (wr_idx >= BRAM_BASE_IDX) && (wr_idx < BRAM_BASE_IDX + BRAM_DEPTH);
    assign wr_is_debug = (wr_idx >= DEBUG_BASE_IDX) && (wr_idx < DEBUG_BASE_IDX + DEBUG_DEPTH);
    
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
        if (!S_AXI_ARESETN) begin
            for (int i = 0; i < NUM_REGS; i++)
                slv_reg[i] <= '0;
        end else if (slv_reg_wren) begin
            if (wr_is_reg) begin
                for (int b = 0; b < C_S_AXI_DATA_WIDTH/8; b++)
                    if (S_AXI_WSTRB[b])
                        slv_reg[wr_idx[3:0]][b*8 +: 8] <= S_AXI_WDATA[b*8 +: 8];
            end
            // We do not write to BRAM
        end
    end
    
    // Writes to the column window go to waveform_disp (registered so they all line up)
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            wd_we   <= 1'b0;
            wd_addr <= '0;
            wd_data <= '0;
            
            dbg_we   <= 1'b0;
            dbg_addr <= '0;
            dbg_data <= '0;
        end else begin
            wd_we    <= slv_reg_wren && wr_is_bram;
            wd_addr  <= 12'(wr_idx - BRAM_BASE_IDX) + ({10'd0, channel} << 9) + ({10'd0, channel} << 7);
            wd_data  <= S_AXI_WDATA[8:0];
            
            dbg_we   <= (slv_reg_wren && wr_is_debug) ? S_AXI_WSTRB : 4'b0;
            dbg_addr <= 10'(wr_idx - DEBUG_BASE_IDX);
            dbg_data <= S_AXI_WDATA[31:0];
        end
    end

    // Write response
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_bvalid <= 1'b0;
            axi_bresp  <= 2'b00;
        end else begin
            if (axi_awready && S_AXI_AWVALID && !axi_bvalid && axi_wready && S_AXI_WVALID) begin
                axi_bvalid <= 1'b1;
                if (wr_is_reg || wr_is_bram || wr_is_debug)
                    axi_bresp  <= 2'b00;        // OKAY
                else
                    axi_bresp  <= 2'b10;        // Subordinate error; writing out of bounds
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
            tc_addr   <= '0;
        end else if (!axi_arready && S_AXI_ARVALID && !axi_rvalid && rvalid_state == RVALID_NO) begin   // Only latch new address if not currently processing last request
            axi_arready <= 1'b1;
            axi_araddr  <= S_AXI_ARADDR;
            // Get address from current signal instead of rd_idx, which will be stale
            // i.e. BRAM needs a whole cycle to read from the address, and rd_idx is
            //  not updated until the next cycle. Updating bram_addr always is okay.
            tc_addr <= 10'(S_AXI_ARADDR[ADDR_LSB +: IDX_WIDTH] - BRAM_BASE_IDX);
        end else begin
            axi_arready <= 1'b0;
        end
    end

    enum logic [1:0] {RVALID_NO, RVALID_FETCH, RVALID_YES} rvalid_state;
    // Read data valid
    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_rvalid <= 1'b0;
            rvalid_state <= RVALID_NO;
            axi_rresp  <= 2'b00;
        end else if (axi_arready && S_AXI_ARVALID && !axi_rvalid) begin
            if (rd_is_reg) begin        // Reading from registers
                axi_rvalid <= 1'b1;             // Go straight to valid, no fetch required
                rvalid_state <= RVALID_YES;     //  ...
                axi_rresp  <= 2'b00;            // OKAY
            end else if (rd_is_bram) begin
                rvalid_state <= RVALID_FETCH;   // Fetching from BRAM
            end else begin
                axi_rvalid <= 1'b1;
                rvalid_state <= RVALID_YES;
                axi_rresp  <= 2'b10;            // Subordinate error; reading out of bounds
            end
        end else if (rvalid_state == RVALID_FETCH) begin
            axi_rvalid <= 1'b1;                 // Valid data is available
            rvalid_state <= RVALID_YES;         //  ...
            axi_rresp  <= 2'b00;                // OKAY
        end else if (axi_rvalid && S_AXI_RREADY) begin
            axi_rvalid <= 1'b0;                 // Valid data has been accepted, deassert rvalid
            rvalid_state <= RVALID_NO;          // Reset the state
        end
    end

    // Read mux. To return a hardware status value for a register, replace
    // that register's entry here (see the note below).
    assign slv_reg_rden = (rd_is_bram) ? 
        (rvalid_state == RVALID_FETCH) :
        (axi_arready & S_AXI_ARVALID & ~axi_rvalid);

    always_comb begin
        if (rd_is_reg) begin
            reg_data_out = 32'b0;
            case (rd_idx[3:0])
                4'h1:
                    reg_data_out = frame_count;
                4'h2:
                    reg_data_out = {15'b0, hs, 15'b0, vs};
                default:
                    reg_data_out = slv_reg[rd_idx[3:0]];
            endcase
        end else if (rd_is_bram) begin
            reg_data_out = {6'b0, tc_data};   // Return the value from BRAM
        end else begin
            reg_data_out = '0;                  // Return 0 otherwise
        end
    end

    always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN)
            axi_rdata <= '0;
        else if (slv_reg_rden)
            axi_rdata <= reg_data_out;
    end

    // Add user logic here

    // Pass status information up to the camera controller
    always_comb begin
        threshold           = slv_reg[0][7:0];
        capture_image       = slv_reg[3][0];
        reset_frame_count   = !S_AXI_ARESETN;
        channel             = slv_reg[4][1:0];
        level_guide         = slv_reg[5][0];
        overlay_mask        = slv_reg[6][0];
    end

    // User logic ends

endmodule