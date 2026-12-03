// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Thu Dec  3 01:37:21 2026
// Host        : DESKTOP-PJ8AA1C running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               x:/Xilinx/VivadoProjects/final-project/IP/camera_controller_1_0/src/blk_mem_gen_1_1/blk_mem_gen_1_sim_netlist.v
// Design      : blk_mem_gen_1
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7s50csga324-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "blk_mem_gen_1,blk_mem_gen_v8_4_5,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "blk_mem_gen_v8_4_5,Vivado 2022.2" *) 
(* NotValidForBitStream *)
module blk_mem_gen_1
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
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA WE" *) input [0:0]wea;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [9:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [25:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [9:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [25:0]doutb;

  wire [9:0]addra;
  wire [9:0]addrb;
  wire clka;
  wire clkb;
  wire [25:0]dina;
  wire [25:0]doutb;
  wire ena;
  wire enb;
  wire [0:0]wea;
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
  wire [25:0]NLW_U0_douta_UNCONNECTED;
  wire [9:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [9:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [25:0]NLW_U0_s_axi_rdata_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_rid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_rresp_UNCONNECTED;

  (* C_ADDRA_WIDTH = "10" *) 
  (* C_ADDRB_WIDTH = "10" *) 
  (* C_ALGORITHM = "1" *) 
  (* C_AXI_ID_WIDTH = "4" *) 
  (* C_AXI_SLAVE_TYPE = "0" *) 
  (* C_AXI_TYPE = "1" *) 
  (* C_BYTE_SIZE = "9" *) 
  (* C_COMMON_CLK = "0" *) 
  (* C_COUNT_18K_BRAM = "0" *) 
  (* C_COUNT_36K_BRAM = "1" *) 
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
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     5.043525 mW" *) 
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
  (* C_INIT_FILE = "blk_mem_gen_1.mem" *) 
  (* C_INIT_FILE_NAME = "no_coe_file_loaded" *) 
  (* C_INTERFACE_TYPE = "0" *) 
  (* C_LOAD_INIT_FILE = "0" *) 
  (* C_MEM_TYPE = "1" *) 
  (* C_MUX_PIPELINE_STAGES = "0" *) 
  (* C_PRIM_TYPE = "1" *) 
  (* C_READ_DEPTH_A = "640" *) 
  (* C_READ_DEPTH_B = "640" *) 
  (* C_READ_LATENCY_A = "1" *) 
  (* C_READ_LATENCY_B = "1" *) 
  (* C_READ_WIDTH_A = "26" *) 
  (* C_READ_WIDTH_B = "26" *) 
  (* C_RSTRAM_A = "0" *) 
  (* C_RSTRAM_B = "0" *) 
  (* C_RST_PRIORITY_A = "CE" *) 
  (* C_RST_PRIORITY_B = "CE" *) 
  (* C_SIM_COLLISION_CHECK = "ALL" *) 
  (* C_USE_BRAM_BLOCK = "0" *) 
  (* C_USE_BYTE_WEA = "0" *) 
  (* C_USE_BYTE_WEB = "0" *) 
  (* C_USE_DEFAULT_DATA = "0" *) 
  (* C_USE_ECC = "0" *) 
  (* C_USE_SOFTECC = "0" *) 
  (* C_USE_URAM = "0" *) 
  (* C_WEA_WIDTH = "1" *) 
  (* C_WEB_WIDTH = "1" *) 
  (* C_WRITE_DEPTH_A = "640" *) 
  (* C_WRITE_DEPTH_B = "640" *) 
  (* C_WRITE_MODE_A = "NO_CHANGE" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "26" *) 
  (* C_WRITE_WIDTH_B = "26" *) 
  (* C_XDEVICEFAMILY = "spartan7" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  blk_mem_gen_1_blk_mem_gen_v8_4_5 U0
       (.addra(addra),
        .addrb(addrb),
        .clka(clka),
        .clkb(clkb),
        .dbiterr(NLW_U0_dbiterr_UNCONNECTED),
        .deepsleep(1'b0),
        .dina(dina),
        .dinb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .douta(NLW_U0_douta_UNCONNECTED[25:0]),
        .doutb(doutb),
        .eccpipece(1'b0),
        .ena(ena),
        .enb(enb),
        .injectdbiterr(1'b0),
        .injectsbiterr(1'b0),
        .rdaddrecc(NLW_U0_rdaddrecc_UNCONNECTED[9:0]),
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
        .s_axi_rdaddrecc(NLW_U0_s_axi_rdaddrecc_UNCONNECTED[9:0]),
        .s_axi_rdata(NLW_U0_s_axi_rdata_UNCONNECTED[25:0]),
        .s_axi_rid(NLW_U0_s_axi_rid_UNCONNECTED[3:0]),
        .s_axi_rlast(NLW_U0_s_axi_rlast_UNCONNECTED),
        .s_axi_rready(1'b0),
        .s_axi_rresp(NLW_U0_s_axi_rresp_UNCONNECTED[1:0]),
        .s_axi_rvalid(NLW_U0_s_axi_rvalid_UNCONNECTED),
        .s_axi_sbiterr(NLW_U0_s_axi_sbiterr_UNCONNECTED),
        .s_axi_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wlast(1'b0),
        .s_axi_wready(NLW_U0_s_axi_wready_UNCONNECTED),
        .s_axi_wstrb(1'b0),
        .s_axi_wvalid(1'b0),
        .sbiterr(NLW_U0_sbiterr_UNCONNECTED),
        .shutdown(1'b0),
        .sleep(1'b0),
        .wea(wea),
        .web(1'b0));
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
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 29280)
`pragma protect data_block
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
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
