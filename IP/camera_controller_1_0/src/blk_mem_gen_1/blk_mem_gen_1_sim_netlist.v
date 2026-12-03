// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Thu Dec  3 00:48:33 2026
// Host        : JetFramework running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Xilinx/VivadoProjects/ece385-final-project/IP/camera_controller_1_0/src/blk_mem_gen_1/blk_mem_gen_1_sim_netlist.v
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
    wea,
    addra,
    dina,
    douta);
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTA, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clka;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA WE" *) input [0:0]wea;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [9:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [25:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DOUT" *) output [25:0]douta;

  wire [9:0]addra;
  wire clka;
  wire [25:0]dina;
  wire [25:0]douta;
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
  wire [25:0]NLW_U0_doutb_UNCONNECTED;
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
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     2.84655 mW" *) 
  (* C_FAMILY = "spartan7" *) 
  (* C_HAS_AXI_ID = "0" *) 
  (* C_HAS_ENA = "0" *) 
  (* C_HAS_ENB = "0" *) 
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
  (* C_MEM_TYPE = "0" *) 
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
  (* C_WRITE_MODE_A = "WRITE_FIRST" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "26" *) 
  (* C_WRITE_WIDTH_B = "26" *) 
  (* C_XDEVICEFAMILY = "spartan7" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  blk_mem_gen_1_blk_mem_gen_v8_4_5 U0
       (.addra(addra),
        .addrb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .clka(clka),
        .clkb(1'b0),
        .dbiterr(NLW_U0_dbiterr_UNCONNECTED),
        .deepsleep(1'b0),
        .dina(dina),
        .dinb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .douta(douta),
        .doutb(NLW_U0_doutb_UNCONNECTED[25:0]),
        .eccpipece(1'b0),
        .ena(1'b0),
        .enb(1'b0),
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
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 28048)
`pragma protect data_block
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
E3cgWg==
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
