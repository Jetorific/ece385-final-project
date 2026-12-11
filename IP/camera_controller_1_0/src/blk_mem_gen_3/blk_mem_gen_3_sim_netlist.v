// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Thu Dec 10 18:21:08 2026
// Host        : DESKTOP-PJ8AA1C running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               x:/Xilinx/VivadoProjects/final-project/IP/camera_controller_1_0/src/blk_mem_gen_3/blk_mem_gen_3_sim_netlist.v
// Design      : blk_mem_gen_3
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7s50csga324-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "blk_mem_gen_3,blk_mem_gen_v8_4_5,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "blk_mem_gen_v8_4_5,Vivado 2022.2" *) 
(* NotValidForBitStream *)
module blk_mem_gen_3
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
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [31:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [9:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [31:0]doutb;

  wire [9:0]addra;
  wire [9:0]addrb;
  wire clka;
  wire clkb;
  wire [31:0]dina;
  wire [31:0]doutb;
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
  wire [31:0]NLW_U0_douta_UNCONNECTED;
  wire [9:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [9:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [31:0]NLW_U0_s_axi_rdata_UNCONNECTED;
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
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     5.254725 mW" *) 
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
  (* C_INIT_FILE = "blk_mem_gen_3.mem" *) 
  (* C_INIT_FILE_NAME = "no_coe_file_loaded" *) 
  (* C_INTERFACE_TYPE = "0" *) 
  (* C_LOAD_INIT_FILE = "0" *) 
  (* C_MEM_TYPE = "1" *) 
  (* C_MUX_PIPELINE_STAGES = "0" *) 
  (* C_PRIM_TYPE = "1" *) 
  (* C_READ_DEPTH_A = "600" *) 
  (* C_READ_DEPTH_B = "600" *) 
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
  (* C_USE_BYTE_WEA = "0" *) 
  (* C_USE_BYTE_WEB = "0" *) 
  (* C_USE_DEFAULT_DATA = "0" *) 
  (* C_USE_ECC = "0" *) 
  (* C_USE_SOFTECC = "0" *) 
  (* C_USE_URAM = "0" *) 
  (* C_WEA_WIDTH = "1" *) 
  (* C_WEB_WIDTH = "1" *) 
  (* C_WRITE_DEPTH_A = "600" *) 
  (* C_WRITE_DEPTH_B = "600" *) 
  (* C_WRITE_MODE_A = "NO_CHANGE" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "32" *) 
  (* C_WRITE_WIDTH_B = "32" *) 
  (* C_XDEVICEFAMILY = "spartan7" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  blk_mem_gen_3_blk_mem_gen_v8_4_5 U0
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
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 28880)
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
