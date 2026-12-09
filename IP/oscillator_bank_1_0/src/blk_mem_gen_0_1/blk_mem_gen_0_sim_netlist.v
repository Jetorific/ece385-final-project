// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Tue Dec  8 13:24:46 2026
// Host        : JetFramework running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/bauer/Documents/VivadoProjects/ece385-final-project/IP/oscillator_bank_1_0/src/blk_mem_gen_0_1/blk_mem_gen_0_sim_netlist.v
// Design      : blk_mem_gen_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7s50csga324-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "blk_mem_gen_0,blk_mem_gen_v8_4_5,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "blk_mem_gen_v8_4_5,Vivado 2022.2" *) 
(* NotValidForBitStream *)
module blk_mem_gen_0
   (clka,
    ena,
    wea,
    addra,
    dina,
    clkb,
    enb,
    addrb,
    doutb);
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTA, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clka;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA EN" *) input ena;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA WE" *) input [3:0]wea;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [10:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [31:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [10:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [31:0]doutb;

  wire [10:0]addra;
  wire [10:0]addrb;
  wire clka;
  wire clkb;
  wire [31:0]dina;
  wire [31:0]doutb;
  wire ena;
  wire enb;
  wire [3:0]wea;
  wire NLW_U0_dbiterr_UNCONNECTED;
  wire NLW_U0_rsta_busy_UNCONNECTED;
  wire NLW_U0_rstb_busy_UNCONNECTED;
  wire NLW_U0_s_axi_arready_UNCONNECTED;
  wire NLW_U0_s_axi_awready_UNCONNECTED;
  wire NLW_U0_s_axi_bvalid_UNCONNECTED;
  wire NLW_U0_s_axi_dbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_rlast_UNCONNECTED;
  wire NLW_U0_s_axi_rvalid_UNCONNECTED;
  wire NLW_U0_s_axi_sbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_wready_UNCONNECTED;
  wire NLW_U0_sbiterr_UNCONNECTED;
  wire [31:0]NLW_U0_douta_UNCONNECTED;
  wire [10:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [10:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [31:0]NLW_U0_s_axi_rdata_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_rid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_rresp_UNCONNECTED;

  (* C_ADDRA_WIDTH = "11" *) 
  (* C_ADDRB_WIDTH = "11" *) 
  (* C_ALGORITHM = "1" *) 
  (* C_AXI_ID_WIDTH = "4" *) 
  (* C_AXI_SLAVE_TYPE = "0" *) 
  (* C_AXI_TYPE = "1" *) 
  (* C_BYTE_SIZE = "8" *) 
  (* C_COMMON_CLK = "0" *) 
  (* C_COUNT_18K_BRAM = "0" *) 
  (* C_COUNT_36K_BRAM = "2" *) 
  (* C_CTRL_ECC_ALGO = "NONE" *) 
  (* C_DEFAULT_DATA = "0" *) 
  (* C_DISABLE_WARN_BHV_COLL = "0" *) 
  (* C_DISABLE_WARN_BHV_RANGE = "0" *) 
  (* C_ELABORATION_DIR = "./" *) 
  (* C_ENABLE_32BIT_ADDRESS = "0" *) 
  (* C_EN_DEEPSLEEP_PIN = "0" *) 
  (* C_EN_ECC_PIPE = "0" *) 
  (* C_EN_RDADDRA_CHG = "0" *) 
  (* C_EN_RDADDRB_CHG = "0" *) 
  (* C_EN_SAFETY_CKT = "0" *) 
  (* C_EN_SHUTDOWN_PIN = "0" *) 
  (* C_EN_SLEEP_PIN = "0" *) 
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     9.6002 mW" *) 
  (* C_FAMILY = "spartan7" *) 
  (* C_HAS_AXI_ID = "0" *) 
  (* C_HAS_ENA = "1" *) 
  (* C_HAS_ENB = "1" *) 
  (* C_HAS_INJECTERR = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_REGCEA = "0" *) 
  (* C_HAS_REGCEB = "0" *) 
  (* C_HAS_RSTA = "0" *) 
  (* C_HAS_RSTB = "0" *) 
  (* C_HAS_SOFTECC_INPUT_REGS_A = "0" *) 
  (* C_HAS_SOFTECC_OUTPUT_REGS_B = "0" *) 
  (* C_INITA_VAL = "0" *) 
  (* C_INITB_VAL = "0" *) 
  (* C_INIT_FILE = "blk_mem_gen_0.mem" *) 
  (* C_INIT_FILE_NAME = "no_coe_file_loaded" *) 
  (* C_INTERFACE_TYPE = "0" *) 
  (* C_LOAD_INIT_FILE = "0" *) 
  (* C_MEM_TYPE = "1" *) 
  (* C_MUX_PIPELINE_STAGES = "0" *) 
  (* C_PRIM_TYPE = "1" *) 
  (* C_READ_DEPTH_A = "2048" *) 
  (* C_READ_DEPTH_B = "2048" *) 
  (* C_READ_LATENCY_A = "1" *) 
  (* C_READ_LATENCY_B = "1" *) 
  (* C_READ_WIDTH_A = "32" *) 
  (* C_READ_WIDTH_B = "32" *) 
  (* C_RSTRAM_A = "0" *) 
  (* C_RSTRAM_B = "0" *) 
  (* C_RST_PRIORITY_A = "CE" *) 
  (* C_RST_PRIORITY_B = "CE" *) 
  (* C_SIM_COLLISION_CHECK = "ALL" *) 
  (* C_USE_BRAM_BLOCK = "0" *) 
  (* C_USE_BYTE_WEA = "1" *) 
  (* C_USE_BYTE_WEB = "1" *) 
  (* C_USE_DEFAULT_DATA = "0" *) 
  (* C_USE_ECC = "0" *) 
  (* C_USE_SOFTECC = "0" *) 
  (* C_USE_URAM = "0" *) 
  (* C_WEA_WIDTH = "4" *) 
  (* C_WEB_WIDTH = "4" *) 
  (* C_WRITE_DEPTH_A = "2048" *) 
  (* C_WRITE_DEPTH_B = "2048" *) 
  (* C_WRITE_MODE_A = "NO_CHANGE" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "32" *) 
  (* C_WRITE_WIDTH_B = "32" *) 
  (* C_XDEVICEFAMILY = "spartan7" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  blk_mem_gen_0_blk_mem_gen_v8_4_5 U0
       (.addra(addra),
        .addrb(addrb),
        .clka(clka),
        .clkb(clkb),
        .dbiterr(NLW_U0_dbiterr_UNCONNECTED),
        .deepsleep(1'b0),
        .dina(dina),
        .dinb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .douta(NLW_U0_douta_UNCONNECTED[31:0]),
        .doutb(doutb),
        .eccpipece(1'b0),
        .ena(ena),
        .enb(enb),
        .injectdbiterr(1'b0),
        .injectsbiterr(1'b0),
        .rdaddrecc(NLW_U0_rdaddrecc_UNCONNECTED[10:0]),
        .regcea(1'b0),
        .regceb(1'b0),
        .rsta(1'b0),
        .rsta_busy(NLW_U0_rsta_busy_UNCONNECTED),
        .rstb(1'b0),
        .rstb_busy(NLW_U0_rstb_busy_UNCONNECTED),
        .s_aclk(1'b0),
        .s_aresetn(1'b0),
        .s_axi_araddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arburst({1'b0,1'b0}),
        .s_axi_arid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arready(NLW_U0_s_axi_arready_UNCONNECTED),
        .s_axi_arsize({1'b0,1'b0,1'b0}),
        .s_axi_arvalid(1'b0),
        .s_axi_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awburst({1'b0,1'b0}),
        .s_axi_awid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awready(NLW_U0_s_axi_awready_UNCONNECTED),
        .s_axi_awsize({1'b0,1'b0,1'b0}),
        .s_axi_awvalid(1'b0),
        .s_axi_bid(NLW_U0_s_axi_bid_UNCONNECTED[3:0]),
        .s_axi_bready(1'b0),
        .s_axi_bresp(NLW_U0_s_axi_bresp_UNCONNECTED[1:0]),
        .s_axi_bvalid(NLW_U0_s_axi_bvalid_UNCONNECTED),
        .s_axi_dbiterr(NLW_U0_s_axi_dbiterr_UNCONNECTED),
        .s_axi_injectdbiterr(1'b0),
        .s_axi_injectsbiterr(1'b0),
        .s_axi_rdaddrecc(NLW_U0_s_axi_rdaddrecc_UNCONNECTED[10:0]),
        .s_axi_rdata(NLW_U0_s_axi_rdata_UNCONNECTED[31:0]),
        .s_axi_rid(NLW_U0_s_axi_rid_UNCONNECTED[3:0]),
        .s_axi_rlast(NLW_U0_s_axi_rlast_UNCONNECTED),
        .s_axi_rready(1'b0),
        .s_axi_rresp(NLW_U0_s_axi_rresp_UNCONNECTED[1:0]),
        .s_axi_rvalid(NLW_U0_s_axi_rvalid_UNCONNECTED),
        .s_axi_sbiterr(NLW_U0_s_axi_sbiterr_UNCONNECTED),
        .s_axi_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wlast(1'b0),
        .s_axi_wready(NLW_U0_s_axi_wready_UNCONNECTED),
        .s_axi_wstrb({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wvalid(1'b0),
        .sbiterr(NLW_U0_sbiterr_UNCONNECTED),
        .shutdown(1'b0),
        .sleep(1'b0),
        .wea(wea),
        .web({1'b0,1'b0,1'b0,1'b0}));
endmodule
`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "XILINX"
`pragma protect encrypt_agent_info = "Xilinx Encryption Tool 2022.2"
`pragma protect key_keyowner="Synopsys", key_keyname="SNPS-VCS-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
VHPlDkoDlWlBfBMvPBmGYmaek3s9hXXhjF28kllYPnaNm3TSnzzpXHWHc8Ye9/2L2yiQfJ1hTWou
Ia/zeQ8h9/dtr6QB5YkyW4wlb/LbMgXb+DGIXPSllNl0IMsRQIcQDbcQm1bO/nlhb+2pjxiuaQrl
DbvxoDwPs7z3LunRxsg=

`pragma protect key_keyowner="Aldec", key_keyname="ALDEC15_001", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
lmIhoX8hXuc7tNV1sXY1K2/gXL7Y7Hq73qQF7+x03UWWTRd3uhGmVQtOMVbhIW+66UkWUHiD26zL
fzqGor8bgSNGpSFyS11k4TwLQT4OfAMGO8C9Qmmh4+VENBnpS9TW+wHzCv8oUwht7xYtYRZvOvYK
F3fMppz2sBkUd1lciw98ZE/UmNkhqBuMfIYF43j45DEJ55PBhOZNg91Ls4v3qBHyBAaYPFFoMry3
d5Fw1PZyFQSEOSSpwgyds2aN0g6oIwl7zm0LJrM9VDAOxBUE50hk+oHr4jj8J8UhHQJnlEHm1Idm
rvxKygNKRvfSpa90NYxZJFYgqnrMYg+19+9aZA==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VELOCE-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
VkyCjO2onoeZWEoYQ/4ue7X5mkHyTYVW9xjdoTsGS4GdP/Q64VaCZL/jr6R8DVDXPMnH7tRMrDpo
jpYBnyzSgOkfgqM+96ioC2fDyAaG4gYgGLmrBR6qK3/mxXwAZZX+GJ9R/eWXkc9h8xN+gsSSX6/M
jIQCgeT6q7PB4dWT6KY=

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VERIF-SIM-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Iub91V+TnhVlZCSLu6iKmFjix71y6/l83OPTs8uewWvkE7WcqYxEKi9fonXEkzAtWzuKwEUqnOlN
VBsNJqPUdKcd22q523mrdt89mpdosWD+hvZdO7ELhJniY5u9h49FFkubpN2JiUTcIcKEYxVNlds4
wyvaYUqbPVH5v2ooJwDdimS4GVn9HerCOgPwfshvQDNlMTxLcYju4v8BHMc5Rub9Q/ihvpQU74v2
ouZ9XIwA+C6pBLwvaqS8jE7HXOokgqJilaX/W/t+KEgiFry/txRTMU9WMD7tCN7lcfjCydmS3Lq+
3u6Hsr0S8BwNjcaDpZDnBTygUJd4JSqREnk33w==

`pragma protect key_keyowner="Real Intent", key_keyname="RI-RSA-KEY-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
U46EWFmKmpZGaWfyL+dokyQtJtaOYsa7HCW/+fdtw9/yHKTWFpmqKBZngBj5rPkNhtTDDCJkqsYj
tUXg1j4tgIBaCQn9B0q/aG+B3gPLrudp9hLL25mVbsfiTzdekiV2hJMmhuMoavKKPJHC6zyW7kZi
80er82OQy8h+Df/fe6TRjH9xEt3/b80tRKUMbxkLfnnkAyyf1KfOhB6/uyI4mwXuQR+DsAbzybKR
YtXpOiW72tGrXTFlzcwbHamWZefqsilVpBw6V5dh33vYKGx50xwWpj76maAkpQrOpB7zufeldJe4
W1UOEN84AZdRTLkVSxamWo/wp8nP9fiGS/ItRw==

`pragma protect key_keyowner="Xilinx", key_keyname="xilinxt_2021_07", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
qczgIJYpE/SzErzK7eWJBGcDFEzDLm8cKbwJbPXuM6YnJxx44W+E60R3war7K2QGFAkOoCDUtDC7
SghJGF32btaDLzeKm0tQ669sBtQmMIaBrlt7I9QBkNM8zN9GL92qxNC9o3UVWMOYy5BmH8nUPgcE
O6lRubeltlrTuDe7UJQ2nEPHcXjpUJJ8dxktyW+LovBy1OxW8g4GRAsmEJsoOEg0HuDdWcc4IshJ
PvwPJ7LblELAKsdkSt65y9VaklaEm7MlH4ImlgIa74TgRmutLUbWxM1QYhGE5rAzFhGU5i3RJOdx
L3N7GGGvLMW2z9NSHbIFX+/eNII9fNJ9nZbgLA==

`pragma protect key_keyowner="Metrics Technologies Inc.", key_keyname="DSim", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Ti1NUgDv8YPk90APMwfu/mRr38QYwAxZfv0T6zQ89YS55t2EquEGVqrEafYX6rTydLOw8le1Oucv
f2oERpSSSTih/ScZneSZmuPE/Zh2BU1Ajv0j+/+0uEWXU+5lLPbDJjnapTmJXih1MYPf0SHpZZmE
BKj2IEBI9MPZlh6bxpa5BWJnyPdAvHf+UNaMXU9+pmbtrzUVebql4mFJu45Z3+ehmFY4FBW3zXMF
44C4TlHACLwL3vHVMCVfeKhgdVDbpE+/IFhTStz7mZ9h9RKGanQcs6YDVM1R+2RKA1QT1fX4FiQc
1V+FGmrm1ujxmFGXwpfNKByVlfCY0oWhRJCYYQ==

`pragma protect key_keyowner="Atrenta", key_keyname="ATR-SG-RSA-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=384)
`pragma protect key_block
HuEXFK0NXt09xU2yxxjng1OLsT+ZEM4EhqBgpr9D2ljw2vDaMBrqEsRQTc2B9soDq3ewDduHJXBd
OGYxkPnoN6LhjULtB2nTgjcH6NxA4puZ1ZNcndDndVBo8rTW5W1OqHq6InAG0CqPpTIkuqz3ECPl
EysI++MCDfH6tIzlekxJFIJ1McJsTq5rFuLzMMcrmkBxgcayDpOcCFuzZzCczxmt/cCCIKmDybwT
OQXmOcLJoYLP4sFu6R9c6xO8i6p++crv2N3eIxZHKbek9xBBZqQM9EYuEtsbkqAs9XZpa16i5njR
BDFxTKcP6r7JgFALJE89AZhBbate5JXWp0v4ECZD18aEL17CipwcWPutNMdG1apzSPP5y59n7rMG
yxBPz1gKHc3Emkl4WcO0hjICxqmO6dMXoY8JvBSf6ry2l0sH9Ihr3Bq5WWmlhPHnoaNr5jl//vNe
KfToWtn97eoVSt1LnmXXnSpdigbHr0UIg8AdkpdkuNRaWdVicDdgSo49

`pragma protect key_keyowner="Cadence Design Systems.", key_keyname="CDS_RSA_KEY_VER_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
mokwst2bn6UxD6V9UdIgCIG1QQ/d0FiJqYGOTI2eHPV6YElaLjnJ8DnQmZnGS95o3x93FDOoa58C
RwYsX1fVoVtXkj1LuZq0k7q9vEe4T8xMjpkeYtIHY9k0Xhy1Lq/xRlfzGAf9fvf9e+f4r7aR/Sb/
uCZxxugG5niTwLENY1n3NthYL0jvo8Fmdw4Qg0nTCGWlVCws+09K0g9/lx6I9EcuHHemcHO3fOZG
lMc4NaPNozKwnyDMoWUkwiVxyFEPFaQLNYqzjvR+CqrWfhFLo96JWhL+eaDoNuZoBVYQtNH5ZwBL
BoO27Pw10lgcReGlZBz3BLO7T4ddynCx0+eSnw==

`pragma protect key_keyowner="Synplicity", key_keyname="SYNP15_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
PiP7AjOQqqouyQMoBQqgWIDhUSViq94rIvGiIJ/UKMDspM/yXw1caE8AhWHTjYckC4yLpPAz5P6s
1Z6flzDPrzVwg4e59X2cc4IMCHhedna0rDO804njcc6amRDTeLsMLTkWfvomB4xwszm2AgT+PRnB
WHd09ZUDVFjiBXT+Oa9AicgGJHrX3w823yBPuAa704kje/SzgtiDpcTU1eLmLhLW7LpEd9KIHd9s
ER7Uk9Orws0Kq9PMTqMX4hMn5K5mFakOeOURiEbUjdv5RiIJ2g/PlQXSItM8fHsBTQa6fOaJwQTI
vHwK3a8ZBHpfT1YH+n7wNiNUZwD4SFXm1QVx4g==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-PREC-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Ul5ZfTHJwMctaNhYRortUZizYMPYRef7uYqPSuMkxsArnxI/cjGh+KRMwzV86hyp/6TXSJIjm5ec
2wX2UONdPN+DOJ84jYC4JbgJQrPnTj7ioD8uLX/WlyPcQzyF5keqFgj5eR5s13FskVWCuAWf5m9w
mhFEKFjVXDAr7gVgAJh/hL8P6Psrnf+LGfiM8JhnDepsHEYykGlpD3fzru2BGgqHWqPqFMcnyVGl
vysaIXiJz/eYKvO8RGcgd3DJAM/wPm9A0m/DWcmSnczOgTjoqkHcBg2H5uJMLvufzmjImi6LYEqq
v04ESDEN31cSUzqUYcayvMFOnI/WNsWbFIa5+Q==

`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 47104)
`pragma protect data_block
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
ZRP7Jry8lIiilkVb6QY0L2wisHvIOg==
`pragma protect end_protected
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
